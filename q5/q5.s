.data 
    file: .string "input.txt" 
    mode: .string "r" 
    yes_msg: .string "Yes\n" 
    no_msg: .string "No\n" 

.text
.global main

main:
    addi sp, sp, -48    
    sd ra, 40(sp)       # Return address
    sd s0, 32(sp)       # s0 = file address
    sd s1, 24(sp)       # s1 = Left Index
    sd s2, 16(sp)       # s2 = Right Index
    sd s3, 8(sp)        # s3 = Left Character
    sd s4, 0(sp)        # s4 = Length Counter

    la a0, file
    la a1, mode 
    call fopen 
    mv s0, a0           

    
    beqz s0, end 

    li s4, 0            # s4 = 0 (Initialize length counter)

compute_length:
    
    mv a0, s0 
    call fgetc 
    
    li t1, -1 
    beq a0, t1, length_computed  
    
    addi s4, s4, 1      # Increment length
    j compute_length

length_computed:
    # Setup our two pointers
    li s1, 0            # s1 (left index) = 0
    addi s2, s4, -1     # s2 (right index) = length - 1

left_pointer:
    
    bge s1, s2, end_yes 

    
    mv a0, s0           # Arg 1: FILE*
    mv a1, s1           # Arg 2: left index
    li a2, 0            # Arg 3: SEEK_SET
    call fseek 

    # 3. Read left char
    mv a0, s0 
    call fgetc 
    mv s3, a0           # Save left char into s3
    
    addi s1, s1, 1      # Increment left index for next time

right_pointer:
    mv a0, s0           # Arg 1: FILE*
    mv a1, s2           # Arg 2: right index
    li a2, 0            # Arg 3: SEEK_SET
    call fseek 

    
    mv a0, s0 
    call fgetc 
    
    
    addi s2, s2, -1     

    
    bne s3, a0, end_no  

   
    j left_pointer 

end_yes:
    la a0, yes_msg
    call printf 
    j close_file

end_no:
    la a0, no_msg
    call printf
    j close_file 

close_file:
    mv a0, s0
    call fclose

end:
    
    ld s4, 0(sp)
    ld s3, 8(sp)
    ld s2, 16(sp)
    ld s1, 24(sp)
    ld s0, 32(sp)
    ld ra, 40(sp)
    addi sp, sp, 48 

    li a0, 0            
    ret