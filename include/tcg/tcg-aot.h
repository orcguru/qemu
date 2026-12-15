/*
 * Tiny Code Generator for QEMU
 *
 * Copyright (c) 2025 Fabrice Bellard
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in
 * all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL
 * THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
 * THE SOFTWARE.
 */

#ifndef TCG_AOT_H
#define TCG_AOT_H

#include <stdio.h>

typedef struct helper_func {
  const char *name;
  uint64_t addr;
} helper_func_t;

typedef unsigned long __attribute__((__vector_size__(16))) v2long;

typedef struct {
    uint32_t left;
    uint32_t right;
    uint8_t  color;
    uint8_t  _pad[3];
    uint64_t key;
    uint64_t value;
    uint32_t _pad2;
} __attribute__((packed, aligned(8))) AOTRBNode;

typedef struct {
    uint32_t root_index;
    uint32_t node_count;
    AOTRBNode nodes[];
} FuncMapSection;

typedef struct aot_range_info {
    uint64_t x_addr_range_begin;
    uint64_t x_addr_range_end;
    char elf_name[256];
    void *jit_hash;
    FILE *jit_ir_fd;
    uint64_t aot_code_base;
    FuncMapSection *funcmap_rbtree_root;
    struct aot_range_info *next;
} aot_range_info_t;

typedef struct jit_ir_dump_info {
    uintptr_t x_load_addr;
    FILE *jit_ir_fd;
    int xmm_info_done;
} jit_ir_dump_info_t;

#endif /* TCG_AOT_H */
