package cpu_types;

    typedef struct packed {
        logic [2:0] opcode;
        logic [1:0] dr;
        logic [1:0] sr;
        logic       ld_reg;
        logic       ld_mar;
        logic       ld_mdr;
        logic       ld_mem;
    } control_t;

endpackage
