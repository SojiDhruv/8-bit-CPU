package cpu_types;

    typedef struct packed {
        logic [2:0] opcode;
        logic [1:0] dr;
        logic [1:0] sr;
        logic       ld_reg;
        logic       ld_mar;
        logic       ld_mdr;
        logic       ld_mem;
        logic       ld_flags;
        logic       mdr_sel;
        logic       mar_sel;
        logic       reg_sel;
    } control_t;

endpackage
