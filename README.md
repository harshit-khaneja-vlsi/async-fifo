# Async FIFO

My CDC practice project. Data is written with one clock and read
with another clock, both clocks are independent. Default size is
32-bit x 16, parameters can change it.

## How I divided it

I made small modules first, then one top module connects them.
That was easier to debug than one big file.

| File | What it does |
|---|---|
| `rtl/async_fifo.v` | top module, only connections |
| `rtl/fifo_mem.v` | memory, write port + read port |
| `rtl/wptr_full.v` | write pointer and full flag |
| `rtl/rptr_empty.v` | read pointer and empty flag |
| `rtl/sync_2ff.v` | 2 flop synchroniser for pointer crossing |

```
 wr_clk side                     rd_clk side
 ------------                    ------------
 wptr_full --gray ptr--> sync_2ff --> rptr_empty
 wptr_full <-- sync_2ff <--gray ptr-- rptr_empty
      \           fifo_mem           /
       +--- write        read -------+
```

## Things I learnt

- Binary pointer cannot cross clock domain directly, many bits
  change together. Gray code changes only 1 bit, so it is safer.
- Full condition was confusing in starting. Next write gray pointer
  equal to synced read gray pointer with top 2 bits flipped.
- First version had combinational full/empty and simulation was
  looping. Making flags registered fixed it.
- `tb/assertions.sv` has SVA checks for Questa type simulators.
  Icarus does not run those, so main checking is in testbench.

## Testbench

`tb/tb_async_fifo.v` fills FIFO fully, drains it, then does random
read/write together (100 MHz write, approx 71 MHz read). A simple
queue in TB works as scoreboard.

## Run

    make sim

## Result (from sim.log)

| Metric | Value |
|---|---|
| Writes = reads = checks | 1,193 |
| Errors | 0 |
| Coverage bins hit | 6/6 (full, empty, wrap, concurrent, write-when-full, read-when-empty) |
