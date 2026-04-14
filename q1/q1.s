.text

# struct Node* make_node(int val)
make_node:
    addi sp, sp, -16
    sd ra, 8(sp)
    sd s0, 0(sp)

    mv s0, a0           # s0 = val
    li a0, 24
    call malloc          # a0 = new node

    sw s0, 0(a0)         # node->val = val
    sd x0, 8(a0)         # node->left = NULL
    sd x0, 16(a0)        # node->right = NULL

    ld s0, 0(sp)
    ld ra, 8(sp)
    addi sp, sp, 16
    ret


# struct Node* get(struct Node* root, int val)
get:
    addi sp, sp, -24
    sd ra, 16(sp)
    sd s0, 8(sp)
    sd s1, 0(sp)

    mv s0, a0            # s0 = root
    mv s1, a1            # s1 = val

    beq a0, x0, get_not_found
    lw t0, 0(a0)         # t0 = root->val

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
    ld ra, 16(sp)
    addi sp, sp, 24
    ret


# struct Node* insert(struct Node* root, int val)
insert:
    addi sp, sp, -24
    sd ra, 16(sp)
    sd s0, 8(sp)
    sd s1, 0(sp)

    mv s0, a0            # s0 = root
    mv s1, a1            # s1 = val

    beq a0, x0, insert_make
    lw t0, 0(a0)         # t0 = root->val

    blt a1, t0, insert_left

insert_right:
    ld t1, 16(s0)
    mv a0, t1
    mv a1, s1
    call insert
    sd a0, 16(s0)        # root->right = insert(right, val)
    mv a0, s0
    j insert_end

insert_left:
    ld t1, 8(s0)
    mv a0, t1
    mv a1, s1
    call insert
    sd a0, 8(s0)         # root->left = insert(left, val)
    mv a0, s0
    j insert_end

insert_make:
    mv a0, s1
    call make_node

insert_end:
    ld s1, 0(sp)
    ld s0, 8(sp)
    ld ra, 16(sp)
    addi sp, sp, 24
    ret


# int getAtMost(int val, struct Node* root)
# Returns greatest value <= val, or -1 if none exists
getAtMost:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    sd s1, 8(sp)
    sd s2, 0(sp)

    mv s0, a0            # s0 = val
    mv s1, a1            # s1 = current node
    li s2, -1             # s2 = best answer so far

getAtMost_loop:
    beq s1, x0, getAtMost_done
    lw t0, 0(s1)         # t0 = node->val

    bgt t0, s0, getAtMost_go_left

    mv s2, t0             # candidate: node->val <= val
    ld s1, 16(s1)         # go right for larger candidate
    j getAtMost_loop

getAtMost_go_left:
    ld s1, 8(s1)
    j getAtMost_loop

getAtMost_done:
    mv a0, s2

    ld s2, 0(sp)
    ld s1, 8(sp)
    ld s0, 16(sp)
    ld ra, 24(sp)
    addi sp, sp, 32
    ret