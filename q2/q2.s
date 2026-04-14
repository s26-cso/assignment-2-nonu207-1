.data
space: .string " "
neg1:  .string "-1"
fmt:   .string "%d"

.text
.global main

main:
    addi sp, sp, -80
    sd ra, 72(sp)
    sd s0, 64(sp)
    sd s1, 56(sp)
    sd s2, 48(sp)
    sd s3, 40(sp)
    sd s4, 32(sp)
    sd s5, 24(sp)
    sd s6, 16(sp)
    sd s7, 8(sp)
    sd s8, 0(sp)

    mv s0, a0              # s0 = argc
    mv s1, a1              # s1 = argv

    addi s2, s0, -1        # s2 = n (number of elements)
    blez s2, end           # if n <= 0, exit

    # Allocate arr[n]
    slli a0, s2, 3
    call malloc
    mv s3, a0              # s3 = arr base

    # Parse argv[1..argc-1] into arr[0..n-1]
    li s4, 0               # i = 0
take_input:
    bge s4, s2, input_done

    addi t0, s4, 1         # argv index = i + 1
    slli t0, t0, 3
    add t0, s1, t0
    ld a0, 0(t0)           # a0 = argv[i+1]
    call atoi

    slli t0, s4, 3
    add t0, s3, t0
    sd a0, 0(t0)           # arr[i] = atoi(argv[i+1])

    addi s4, s4, 1
    j take_input

input_done:
    # Allocate stack[n]
    slli a0, s2, 3
    call malloc
    mv s5, a0              # s5 = stack base

    # Allocate result[n] and initialize to -1
    slli a0, s2, 3
    call malloc
    mv s6, a0              # s6 = result base

    li t0, 0
init_result:
    bge t0, s2, done_init
    slli t1, t0, 3
    add t1, s6, t1
    li t2, -1
    sd t2, 0(t1)           # result[i] = -1
    addi t0, t0, 1
    j init_result

done_init:
    # Next greater element algorithm (right to left)
    # s4 = i, s7 = stack size
    addi s4, s2, -1        # i = n - 1
    li s7, 0               # stack_size = 0

algorithm_loop:
    bltz s4, print_results

    # Load arr[i]
    slli t0, s4, 3
    add t0, s3, t0
    ld t2, 0(t0)           # t2 = arr[i]

while_loop:
    beqz s7, while_end     # if stack empty, break

    # Load stack.top() (an index)
    addi t1, s7, -1
    slli t1, t1, 3
    add t1, s5, t1
    ld t3, 0(t1)           # t3 = stack.top() (index)

    # Load arr[stack.top()]
    slli t4, t3, 3
    add t4, s3, t4
    ld t5, 0(t4)           # t5 = arr[stack.top()]

    bgt t5, t2, while_end  # if arr[top] > arr[i], break
    addi s7, s7, -1        # stack.pop()
    j while_loop

while_end:
    beqz s7, push_i        # if stack empty, skip

    # result[i] = stack.top()
    addi t1, s7, -1
    slli t1, t1, 3
    add t1, s5, t1
    ld t3, 0(t1)           # t3 = stack.top()

    slli t0, s4, 3
    add t0, s6, t0
    sd t3, 0(t0)           # result[i] = stack.top()

push_i:
    # stack.push(i)
    slli t0, s7, 3
    add t0, s5, t0
    sd s4, 0(t0)
    addi s7, s7, 1

    addi s4, s4, -1
    j algorithm_loop

# Print results: space-separated
print_results:
    li s4, 0

print_loop:
    bge s4, s2, end

    slli t0, s4, 3
    add t0, s6, t0
    ld a1, 0(t0)           # a1 = result[i]

    la a0, fmt
    call printf

    # Print space between elements (not after last)
    addi t0, s4, 1
    bge t0, s2, skip_space
    la a0, space
    call printf
skip_space:

    addi s4, s4, 1
    j print_loop

end:
    li a0, 10
    call putchar            # trailing newline

    ld s8, 0(sp)
    ld s7, 8(sp)
    ld s6, 16(sp)
    ld s5, 24(sp)
    ld s4, 32(sp)
    ld s3, 40(sp)
    ld s2, 48(sp)
    ld s1, 56(sp)
    ld s0, 64(sp)
    ld ra, 72(sp)
    addi sp, sp, 80

    li a0, 0
    ret