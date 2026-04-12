.text
.global main

make_node:
    addi sp, sp, -8
    sd s0, 0(sp)

    mv s0, a0          # save val

    li a0, 24
    call malloc        # a0 = pointer

    sw s0, 0(a0)       # val
    sd x0, 8(a0)       # left = NULL
    sd x0, 16(a0)      # right = NULL

    ld s0, 0(sp)
    addi sp, sp, 8
    ret


get:
    addi sp, sp, -16
    sd s0, 8(sp)
    sd s1, 0(sp)

    mv s0, a0
    mv s1, a1

    beq a0, x0, get_not_found

    lw t0, 0(a0)

    beq t0, a1, get_equal
    blt a1, t0, get_left
    j get_right

get_equal:
    mv a0, s0
    j get_end

get_left:
    ld t1, 8(s0)
    mv a0, t1
    mv a1, s1
    call get
    j get_end

get_right:
    ld t2, 16(s0)
    mv a0, t2
    mv a1, s1
    call get
    j get_end

get_not_found:
    li a0, 0

get_end:
    ld s1, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 16
    ret



insert:
    addi sp, sp, -16
    sd s0, 8(sp)
    sd s1, 0(sp)

    mv s0, a0      # root
    mv s1, a1      # val

    beq a0, x0, insert_make

    lw t0, 0(a0)

    blt a1, t0, insert_left

insert_right:
    ld t1, 16(s0)
    mv a0, t1
    mv a1, s1
    call insert

    sd a0, 16(s0)
    mv a0, s0
    j insert_end

insert_left:
    ld t1, 8(s0)
    mv a0, t1
    mv a1, s1
    call insert

    sd a0, 8(s0)
    mv a0, s0
    j insert_end

insert_make:
    mv a0, s1
    call make_node

insert_end:
    ld s1, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 16
    ret