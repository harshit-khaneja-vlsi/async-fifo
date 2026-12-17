# Asynchronous FIFO (CDC)
Parameterised async FIFO (default 32-bit x 16) crossing independent
write/read clock domains.

## Architecture
- Gray-code read/write pointers (single-bit change per increment)
- 2-flop synchronisers in both directions
- Registered full/empty flags (Cummings style): full when next write
  Gray pointer equals synchronised read pointer with top two bits
  inverted; empty when next read Gray pointer catches synchronised
  write pointer
- `tb/assertions.sv`: SVA bind file (Gray one-hot-change, flag covers)
  for QuestaSim/VCS/Xcelium

## Verification
Self-checking TB (`tb/tb_async_fifo.v`): scoreboard queue, fill-to-full,
drain-to-empty, then constrained-random concurrent traffic at
100 MHz write / ~71 MHz read, manual functional-coverage bins.

## Run
    make sim        # Icarus Verilog

## Measured results (Icarus Verilog 12.0, see sim.log)
| Metric | Value |
|---|---|
| Writes = reads = scoreboard checks | 1,193 |
| Errors | 0 |
| Functional coverage bins | 6/6 (100%): full, empty, pointer wrap, concurrent R/W, write-when-full, read-when-empty |
