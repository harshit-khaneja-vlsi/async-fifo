# Async FIFO

My CDC practice project. Data is written with one clock and read with another clock, both clocks are independent. Default size is 32-bit x 16, parameters can change it.

## How I divided it

I made small modules first, then one top module connects them. That was easier to debug than one big file.

| File | What it does |
|---|---|
| `rtl/async_fifo.v` | top module, only connections |
| `rtl/fifo_mem.v` | memory, write port + read port |
| `rtl/wptr_full.v` | write pointer and full flag |
| `rtl/rptr_empty.v` | read pointer and empty flag |
| `rtl/sync_2ff.v` | 2 flop synchroniser for pointer crossing |

```
wr_clk side                       rd_clk side
-----------                       -----------
wptr_full --gray ptr--> sync_2ff --> rptr_empty
rptr_empty --gray ptr--> sync_2ff --> wptr_full
```

Main idea: pointers cross the clock boundary in Gray code (only 1 bit changes), through 2 flops. Full and empty are made by comparing Gray pointers, I did not compare binary pointers directly across clocks.

## Run

```
make sim
```

Testbench: `tb/tb_async_fifo.v` - directed fill/drain, wrap-around, then random traffic with different write/read clock periods. A scoreboard queue checks every read data against what was written.

## Result

- Scoreboard checks: 1,193
- Errors: 0
- Coverage bins hit: 6/6
