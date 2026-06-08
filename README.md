# Serial Bus Design — System Bus RTL

**EN 4020: Advanced Digital Systems — Assignment 1**  
University of Moratuwa, Faculty of Engineering  
Department of Electronic and Telecommunication Engineering  
December 2020

**Authors:**  
- T.T.N Bahavan (160050H)  
- A.M Thathsara (160626F)

---

## Overview

A fully integrated RTL implementation and self-checking testbench for a **Serial Bus** with a centralized arbiter, **2 Masters** and **3 Slaves**. The design supports **split transactions**, priority-based arbitration, and a self-selecting address decoder scheme.

Key properties:
- POSEDGE clocked, active-low asynchronous reset
- Serial address and data transfer protocol
- Centralized bus arbiter with priority-level access control
- Split transaction support (bus reuse while a slave device is busy)

---

## Repository Structure

```
bus_arbiter/
├── rtl/
│   ├── top.v               # Top-level module, wires all components together
│   ├── busArbitor.v        # Centralized bus arbiter FSM
│   ├── masterInterface.v   # Master interface FSM
│   ├── addrDecode.v        # Address decoder (one per slave)
│   ├── slaveInterface.v    # Slave interface FSM
│   └── log.v               # Utility: count2width function (included by RTL modules)
└── tb/
    ├── top_TB.v            # Top-level self-checking testbench
    ├── MasterTb.v          # Master interface testbench
    ├── slaveInterfaceTB.v  # Slave interface testbench
    └── addrDecodeTB.v      # Address decoder testbench
```

---

## Design Parameters

| Parameter | Value | Description |
|---|---|---|
| `DATA_BUS_WIDTH` | 16 | Parallel data bus width (bits) |
| `ADDR_BUS_WIDTH` | 16 | Parallel address bus width (bits) |
| `ADDR_SERIAL_BIT_WIDTH` | 19 | Serial address stream width (1 start + 1 read + 1 write + 16 addr) |
| `DATA_SERIAL_BIT_WIDTH` | 17 | Serial data stream width (1 start + 16 data) |
| `NUM_OF_MASTERS` | 2 | Number of bus masters |
| `NUM_OF_SLAVES` | 3 | Number of bus slaves |

**Slave address map:**

| Slave | Address Range |
|---|---|
| Slave 1 | 0 – 1023 |
| Slave 2 | 1024 – 2047 |
| Slave 3 | 2048 – 4095 |

---

## Serial Protocol

### Address Phase Format (19 bits)

```
[18]        [17]       [16]         [15:0]
Start_bit   Read_bit   Write_bit    Address
  (1)
```

### Data Phase Format (17 bits)

```
[16]        [15:0]
Start_bit   Data
  (1)
```

---

## Module Descriptions

### `top.v` — Top Level

Connects all components: the bus arbiter, 2 master interfaces, 3 address decoders, and 3 slave interfaces. Routes serial address/data buses and arbitration signals between modules.

### `busArbitor.v` — Bus Arbiter

Centralized FSM that controls bus access across all masters and slaves.

**States:** `IDLE → M1_GRANT / M2_GRANT → S1/S2/S3_ADDRESSED → RELEASE`

- Master 1 has higher priority than Master 2
- Grants bus access to the highest-priority requesting master
- Tracks which slave each master is communicating with via status registers
- Handles split transactions: blocks a master using `mSplitOut`, releases it when the slave becomes free via `unsplitIn` → `RELEASE_STATE`
- `unsplitIn` has higher priority than new master requests to prevent deadlock (Special Case: a high-priority master cannot repeatedly block a split slave)

### `masterInterface.v` — Master Interface

FSM that interfaces a master device to the serial bus.

**States:** `IDLE → REQUESTING → ADDRESSING → JUNCTION → SPLIT_ROOM / SWAP → COMPLETE`

- Serially shifts the address phase (`{start, read, write, address}`) out to the address decoders
- Waits in `SPLITROOM_STATE` if the transaction is split; resumes on `releasedIn`
- Performs data swap with the slave in `SWAP_STATE`

### `addrDecode.v` — Address Decoder

One instance per slave. Receives the serial address bitstream, checks if the address falls within the slave's configured range, and signals the arbiter accordingly.

**States:** `IDLE → CHECK_RANGE → SPLIT`

- Loads the serial bitstream into a shift register; the MSB going high indicates a full address
- On a range hit: asserts `slaveHitOut` and (when `addrReadyIn` is high) presents the decoded address on `addrOut`
- On a range miss: asserts `slaveNotHitOut` and clears the register
- If in split state when a hit occurs: clears immediately and signals the arbiter

### `slaveInterface.v` — Slave Interface

FSM that interfaces a slave device to the serial bus.

**States:** `IDLE → JUNCTION → SPLIT / UNSPLIT → FETCH_DATA / WRITE_SWAP → READ_SWAP / WRITE_COMPLETE`

- **Read:** fetches data from the slave device, loads it into `data_reg`, signals `preSwapOut`, and shifts the data serially to the master
- **Write:** receives the serial data bitstream from the master, then writes the address and data to the slave device; waits for `slaveWriteResponseIn`
- **Split:** if `busyIn` is asserted at the junction, goes into `SPLIT_STATE`; when the slave device becomes free, transitions to `UNSPLIT_STATE` and requests bus release from the arbiter

### `log.v` — Utility Include

Contains the `count2width` function used to compute the minimum register width needed for a given counter value. Included via `` `include "log.v" `` in `busArbitor`, `masterInterface`, and `slaveInterface`.

---

## Transactions

### Normal Transaction

1. Master requests bus via `requestOut`
2. Arbiter grants access (`grantAccessOut`)
3. Master serially shifts address to all address decoders
4. Matching address decoder asserts `slaveHitOut`; arbiter moves to ADDRESSED state
5. Slave asserts `swapGrantOut` when ready for data transfer
6. Data is exchanged between master and slave (read or write)
7. Master asserts `endOut` (dismissedIn); arbiter returns to IDLE

### Split Transaction

1. Steps 1–4 same as above
2. Slave device is busy → slave asserts `splitOut`
3. Arbiter asserts `mSplitOut` on the master, blocks it; returns to IDLE
4. Arbiter services other masters in the meantime
5. Slave device becomes free → slave asserts `unsplitOut`
6. Arbiter goes to `RELEASE_STATE`, re-grants bus to the blocked master
7. Transaction resumes from data phase; master completes and asserts `endOut`

---

## Running Simulations

The testbenches are written for standard Verilog simulators (ModelSim, Vivado xsim, Icarus Verilog, etc.).

**Example with Icarus Verilog:**

```bash
# Compile and run the top-level testbench
iverilog -o sim_top \
  rtl/log.v rtl/busArbitor.v rtl/masterInterface.v \
  rtl/addrDecode.v rtl/slaveInterface.v rtl/top.v \
  tb/top_TB.v
vvp sim_top

# Compile and run the address decoder testbench
iverilog -o sim_addr \
  rtl/log.v rtl/addrDecode.v \
  tb/addrDecodeTB.v
vvp sim_addr

# Compile and run the slave interface testbench
iverilog -o sim_slave \
  rtl/log.v rtl/slaveInterface.v \
  tb/slaveInterfaceTB.v
vvp sim_slave
```

> **Note:** `MasterTb.v` references external `Master` and `Shifter` modules that are not included in this repository. These were separate files used during development.

---

## Notes

- The comment header on `masterInterface.v` reads "Address Decoder" — this is a copy-paste error in the original source. The module is `masterInterface`.
- `log.v` contains only a function definition (no `module`/`endmodule`) and is intended to be used via `` `include ``, not compiled standalone.
- The arbiter uses a 2-element status register array (`status_reg1`, `status_reg2`) to track which slave each master is currently communicating with, enabling concurrent split transaction tracking for both masters.
