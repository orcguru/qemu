#ifndef OPERAND_H
#define OPERAND_H

#include <stdint.h>
#include <stdbool.h>
#include "tcg_ast.h"

typedef enum __attribute__((packed)) {
    OP_INVALID,
    OP_SLOT,
    OP_IMM,
    OP_LABEL,
    OP_RELOP,
    OP_ATTR,
    OP_SYMBOL,
    OP_VEC,
    OP_ENV,
    OP_ARG,
} OperandKind;

typedef struct __attribute__((packed)) {
    SlotType type;
    uint16_t idx;
    LLVMType op_type;
} SlotInfo;

typedef struct __attribute__((packed)) {
    uint8_t idx;
    uint8_t offset;
    LLVMType op_type;
} VecInfo;

typedef struct __attribute__((packed)) {
    uint64_t offset;
    LLVMType op_type;
} EnvInfo;

typedef struct __attribute__((packed)) {
    uint64_t val;
    LLVMType op_type;
} ImmInfo;

typedef struct __attribute__((packed)) {
    int idx;
    LLVMType op_type;
} ArgInfo;

typedef struct __attribute__((packed)) {
    OperandKind kind;
    union {
        SlotInfo   slot;
        VecInfo    vec;
        EnvInfo    env;
        ImmInfo    imm;
        uint16_t   label;
        RelopType  relop;
        AttrSrcInfo attr_info;
        HelperType symbol;
        ArgInfo    arg;
    };
} Operand;

typedef struct {
    Operand *data;
    int      len;
    int      cap;
} OpList;

#endif
