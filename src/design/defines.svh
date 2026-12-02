
// System
`define SYS_CLK_PERIOD         20
`define SYS_CLK_EDGE           (`SYS_CLK_PERIOD/2)
`define SYS_CLK_FREQ           (1e9/`SYS_CLK_PERIOD)

// FEC parameters
parameter int WIDTH = 4;
parameter int DEPTH = 4;
