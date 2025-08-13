.data
	# Labels for the values
	N: .word 0                            	# Variable to store N
	M: .word 0                            	# Variable to store M
	p: .word 0                             	# Variable to store p
	s: .word 0                             	# Variable to store s
	output_size: .word 0			# To store output size
	padded_image_size: .word 0       	# To store padded image size
	padded_image: .word 0:225
	float_ten: .float 10.0
	ten_float: .float 10.0       		# Store the floating-point value 10.0 in memory
	float_zero: .float 0.0       		# Store the floating-point value 0.0 in memory
	zero_float:     .float 0.0
	space: .asciiz " "       		# ASCII space character
	half_float:     .float 0.5

	# Pre-determined variables for grading
    	image:      .word 0:49          	# 7x7 image matrix (max) initialized to 0
    	kernel:     .word 0:16          	# 4x4 kernel matrix (max) initialized to 0
    	out:        .word 0:196         	# 14x14 output matrix (max) initialized to 0
    	out_put:    .float 0.0:196
    	
    	# Buffer for reading the file content
    	buffer: .space 1024        	
    	
    	# File names (Updated for Windows)
    	input_filename:     .asciiz "input_matrix.txt"
    	output_filename:    .asciiz "output_matrix.txt"
    	
    	#error_message
    	error_message: .asciiz "Error: size not match\n"
.text
main:
#-----------------------------Read file------------------------------------#
    # Open the input file
    li $v0, 13
    la $a0, input_filename 
    li $a1, 0
    syscall
    move $s0, $v0
    
    # Read the file content
    li $v0, 14                  # Syscall for read file
    move $a0, $s0               # File descriptor
    la $a1, buffer              # Buffer to store data
    li $a2, 1024                # Number of bytes to read
    syscall

    # Close the file
    li $v0, 16                  # Syscall for close file
    move $a0, $s0               # File descriptor
    syscall
#---------------------------------End-read file--------------------------------#

#---------------------------------Read 1st line--------------------------------#
    la $t0, buffer              # Load starting address of buffer (pointer)

    # Read N
    lb $t1, 0($t0)              # Load the current character at buffer pointer
    subi $t1, $t1, 48           # Convert ASCII to integer
    sw $t1, N                   # Store value in N
    addi $t0, $t0, 4            # Move pointer 4 bytes forward

    # Read M
    lb $t2, 0($t0)              # Load the current character at buffer pointer
    subi $t2, $t2, 48           # Convert ASCII to integer
    sw $t2, M                   # Store value in M
    addi $t0, $t0, 4            # Move pointer 4 bytes forward

    # Read p
    lb $t3, 0($t0)              # Load the current character at buffer pointer
    subi $t3, $t3, 48           # Convert ASCII to integer
    sw $t3, p                   # Store value in p
    addi $t0, $t0, 4            # Move pointer 4 bytes forward

    # Read s
    lb $t4, 0($t0)              # Load the current character at buffer pointer
    subi $t4, $t4, 48           # Convert ASCII to integer
    sw $t4, s                   # Store value in s
#---------------------------------End of Read 1st Line--------------------------------#

#---------------------------------Move to Next Line----------------------------#
read_next_line:
    addi $t0, $t0, 1            # Move to the next byte in the buffer
    lb $t5, 0($t0)              # Load the current byte
    beq $t5, 10, new_line_found # If newline (ASCII 10) is found, break the loop
    j read_next_line            # Otherwise, keep checking

new_line_found:
    addi $t0, $t0, 1            # Move to the next byte after the newline
#---------------------------------Move to Next Line----------------------------#

#---------------------------------Read 2nd line--------------------------------#
    la $t6, image              	# Load the base address of the image array
    
read_image:
    #Initialize
    li $t1, 0                   # $t1 will store the integer part (initialize to 0)
    li $t2, 0                   # $t2 will store the fraction part (initialize to 0)
    li $t3, 0			# $t3 = 0: positive number, $t3 = 1: negative number
    
    lb $t5, 0($t0)              # Load the current character
    
    #Negative check
    beq $t5, 45, set_neg_flag 	# If '-' set neg flag to 1 and move to next character
    j read_integer
    
set_neg_flag:
    addi $t3, $t3, 1		# $t3 = 1: negative number
    addi $t0, $t0, 1            # Move to the next byte after the negative sign "-"
    j read_integer
    
read_integer:
    lb $t5, 0($t0)              # Load the current character
    
    addi $t5, $t5, -48          # Convert ASCII to integer ('0' -> 0, '1' -> 1, ...)
    mul $t1, $t1, 10           	# Multiply current value by 10 to shift left
    add $t1, $t1, $t5           # The integer part

    addi $t0, $t0, 1           	# Move pointer to the next character
    lb $t5, 0($t0)              # Load the current character
    # Check if it is not a digit ('0' to '9')
    blt $t5, 48, read_integer_end
    bgt $t5, 57, read_integer_end
    
    j read_integer             	# Continue reading if not the end of integer part
    
read_integer_end:
    addi $t0, $t0, 1           	# Move pointer to the next character
    
    lb $t5, 0($t0)              # Load the current character
    addi $t5, $t5, -48          # Convert ASCII to integer ('0' -> 0, '1' -> 1, ...)
    add $t2, $t2, $t5           # Add to fractional part
    
    addi $t0, $t0, 2            # Move pointer 2 byte forward
    
    # Convert the integer part to float
    mtc1 $t1, $f0               # Move integer part into $f0 (floating-point register)
    cvt.s.w $f0, $f0            # Convert integer in $f0 to float
    
    # Convert fractional part to float
    mtc1 $t2, $f1               # Move fractional part into $f1
    cvt.s.w $f1, $f1            # Convert fractional part to float
    la $t7, float_ten           # Load address of float_ten
    l.s $f2, 0($t7)             # Load 10.0 into $f2

    div.s $f1, $f1, $f2         # Divide fractional part by 10.0 to make it decimal
    
    # Add the integer and fractional parts together
    add.s $f12, $f0, $f1        # $f12 now contains the full floating-point number
    
    beq $t3, 1, convert_to_neg
    j store_to_image

convert_to_neg:
    
    la $t4, float_zero          # Load address of float_zero
    l.s $f2, 0($t4)             # Load 0.0 into $f2
    sub.s $f12, $f2, $f12
    j store_to_image

store_to_image:
    # Store the floating-point value into the image array
    swc1 $f12, 0($t6)          	# Store the value in $f12 into image
    
    lb $t5, 0($t0)              # Load the current character
    beq $t5, 10, kernel_read
    
    addi $t6, $t6, 4           	# Move pointer to the next index of image matrix
    j read_image
#---------------------------------End Read 2nd line--------------------------------#

#---------------------------------Read 3rd line------------------------------------#
kernel_read:
    addi $t0, $t0, 1            # Move to the next byte after the newline
    la $t6, kernel              # Load the base address of the kernel array
    
read_kernel:
    #Initialize
    li $t1, 0                   # $t1 will store the integer part (initialize to 0)
    li $t2, 0                   # $t2 will store the fraction part (initialize to 0)
    li $t3, 0			# $t3 = 0: positive number, $t3 = 1: negative number
    
    lb $t5, 0($t0)              # Load the current character
    
    #Negative check
    beq $t5, 45, set_neg_flag_kernel 	# If '-' set neg flag to 1 and move to next character
    j read_integer_kernel
    
set_neg_flag_kernel:
    addi $t3, $t3, 1		# $t3 = 1: negative number
    addi $t0, $t0, 1            # Move to the next byte after the negative sign "-"
    j read_integer_kernel
    
read_integer_kernel:
    lb $t5, 0($t0)              # Load the current character
    
    addi $t5, $t5, -48          # Convert ASCII to integer ('0' -> 0, '1' -> 1, ...)
    mul $t1, $t1, 10           	# Multiply current value by 10 to shift left
    add $t1, $t1, $t5           # The integer part

    addi $t0, $t0, 1           	# Move pointer to the next character
    lb $t5, 0($t0)              # Load the current character
    # Check if it is not a digit ('0' to '9')
    blt $t5, 48, read_integer_end_kernel
    bgt $t5, 57, read_integer_end_kernel
    
    j read_integer_kernel             	# Continue reading if not the end of integer part
    
read_integer_end_kernel:
    addi $t0, $t0, 1           	# Move pointer to the next character
    
    lb $t5, 0($t0)              # Load the current character
    addi $t5, $t5, -48          # Convert ASCII to integer ('0' -> 0, '1' -> 1, ...)
    add $t2, $t2, $t5           # Add to fractional part
    
    addi $t0, $t0, 2            # Move pointer 2 byte forward
    
    # Convert the integer part to float
    mtc1 $t1, $f0               # Move integer part into $f0 (floating-point register)
    cvt.s.w $f0, $f0            # Convert integer in $f0 to float
    
    # Convert fractional part to float
    mtc1 $t2, $f1               # Move fractional part into $f1
    cvt.s.w $f1, $f1            # Convert fractional part to float
    la $t7, float_ten           # Load address of float_ten
    l.s $f2, 0($t7)             # Load 10.0 into $f2

    div.s $f1, $f1, $f2         # Divide fractional part by 10.0 to make it decimal
    
    # Add the integer and fractional parts together
    add.s $f12, $f0, $f1        # $f12 now contains the full floating-point number
     
    beq $t3, 1, convert_to_neg_kernel
    j store_to_kernel

convert_to_neg_kernel:
    la $t4, float_zero          # Load address of float_zero
    l.s $f2, 0($t4)             # Load 0.0 into $f2
    sub.s $f12, $f2, $f12
    j store_to_kernel

store_to_kernel:
    # Store the floating-point value into the image array
    swc1 $f12, 0($t6)          	# Store the value in $f12 into kernel
    
    lb $t5, 0($t0)              # Load the current character
    beq $t5, 0, padding_image
    
    addi $t6, $t6, 4           	# Move pointer to the next index of kernel
    j read_kernel
#---------------------------------End Read 3rd line--------------------------------#

#---------------------------------Padding image------------------------------------#
padding_image:
    # Check if p == 0
    lw $t0, p              # $t0 = p
    beqz $t0, copy_image_to_padded_image         # If p == 0, jump to copy_image_to_padded_image

    # Load N and p
    lw $t1, N              # $t1 = N
    lw $t2, p              # $t2 = p

    # Calculate padded dimension: N + 2p
    add $t3, $t1, $t2      # $t3 = N + p
    add $t3, $t3, $t2      # $t3 = N + 2p

    # Calculate total padded image size: (N + 2p) * (N + 2p)
    mul $t4, $t3, $t3      # $t4 = (N + 2p) * (N + 2p)

    # Base addresses
    la $t5, image          # $t5 = base address of image
    la $t6, padded_image   # $t6 = base address of padded_image

    # Initialize row index i = 0
    li $t0, 0              # $t0 = i

copy_image_row_loop:
    bge $t0, $t1, done_padding  # if i >= N, exit loop

    # Initialize column index j = 0
    li $t7, 0              # $t7 = j

copy_image_col_loop:
    bge $t7, $t1, next_row      # if j >= N, move to next row

    # Calculate address of image[i][j]
    mul $t8, $t0, $t1            # $t8 = i * N
    add $t8, $t8, $t7            # $t8 = i * N + j
    sll $t8, $t8, 2              # $t8 *= 4 (byte offset)
    add $t8, $t5, $t8            # $t8 = address of image[i][j]

    # Load image[i][j]
    lwc1 $f0, 0($t8)              # Load image[i][j] into $f0

    # Calculate address in padded_image[(i+p)][(j+p)]
    # Address = base_padded_image + ((i + p) * (N + 2p) + (j + p)) * 4
    add $t9, $t0, $t2            # $t9 = i + p
    mul $t9, $t9, $t3            # $t9 = (i + p) * (N + 2p)
    add $t9, $t9, $t7            # $t9 = (i + p) * (N + 2p) + j
    add $t9, $t9, $t2            # $t9 = (i + p) * (N + 2p) + j + p
    sll $t9, $t9, 2              # $t9 *= 4 (byte offset)
    add $t9, $t6, $t9            # $t9 = address in padded_image

    # Store the value into padded_image
    swc1 $f0, 0($t9)              # Store $f0 into padded_image[(i+p)][(j+p)]

    # Increment j
    addi $t7, $t7, 1              # j++

    j copy_image_col_loop         # Repeat for next column

next_row:
    # Increment i
    addi $t0, $t0, 1              # i++
    j copy_image_row_loop         # Repeat for next row

done_padding:
    j convolution
    # Padding completed
#---------------------------------End Padding image--------------------------------#
#---------------------------Copy Image to Padded Image (p == 0)-----------------------#
copy_image_to_padded_image:
    la $t5, image          # $t5 = base address of image
    la $t6, padded_image   # $t6 = base address of padded_image
    lw $t1, N              # Load N
    
    # Calculate total number of elements: N * N
    mul $t3, $t1, $t1      # $t3 = N * N
    
    li $t0, 0              # i = 0

loop_copy_image:
    bge $t0, $t3, size_check     # if i >= N*M, exit loop
    lwc1 $f0, 0($t5)        # Load image[i] into $f0
    swc1 $f0, 0($t6)        # Store $f0 into padded_image[i]
    addi $t5, $t5, 4        # Move to next word in image
    addi $t6, $t6, 4        # Move to next word in padded_image
    addi $t0, $t0, 1        # i++
    j loop_copy_image
#---------------------------End Copy Image to Padded Image--------------------------#

#---------------------------Check image > padded image size--------------------------#
size_check:
    # Calculate padded dimension: N + 2p
    lw $t1, N
    lw $t2, p
    add $t3, $t1, $t2
    add $t3, $t3, $t2

    # Check if kernel size is larger than padded image size
    lw $t4, M
    bgt $t4, $t3, size_mismatch
    j convolution
size_mismatch:
    # Open the output file
    la $a0, output_filename
    li $a1, 1
    li $v0, 13
    syscall
    move $s2, $v0

    # Write the error message to the file
    move $a0, $s2
    la $a1, error_message
    li $a2, 21
    li $v0, 15
    syscall

    # Close the file
    move $a0, $s2
    li $v0, 16
    syscall

    # Exit the program
    li $v0, 10
    syscall
#---------------------------Check image > padded image size--------------------------#

#---------------------------Convolution--------------------------#
convolution:
    # Load necessary values into saved registers
    lw $s0, N           # $s0 = N
    lw $s1, p           # $s1 = p
    lw $s2, M           # $s2 = M
    lw $s3, s           # $s3 = s

    # Calculate P = N + 2p
    add $s4, $s0, $s1   # $s4 = N + p
    add $s4, $s4, $s1   # $s4 = P = N + 2p

    # Calculate output_size = ((P - M) / s) + 1
    sub $s5, $s4, $s2   # $s5 = P - M
    div $s5, $s3        # Divide (P - M) by s
    mflo $s5            # $s5 = (P - M) / s
    addi $s5, $s5, 1    # $s5 = output_size
    
    mul $s6, $s5, $s5
    sw $s6, output_size
    
    # Initialize row = 0
    li $s6, 0           # $s6 = row

loop_row:
    bge $s6, $s5, end_convolution  # if row >= output_size, exit loop

    # Initialize col = 0
    li $s7, 0           # $s7 = col

loop_col:
    bge $s7, $s5, next_row_convolution         # if col >= output_size, move to next row

    # Initialize sum = 0.0
    la $a0, float_zero              # Load address of float_zero
    l.s $f4, 0($a0)                 # $f4 = sum = 0.0

    # Calculate start_row = row * s
    mul $t0, $s6, $s3               # $t0 = row * s (start_row)

    # Calculate start_col = col * s
    mul $t1, $s7, $s3               # $t1 = col * s (start_col)

    # Initialize i = 0
    li $t2, 0                        # $t2 = i

loop_i:
    bge $t2, $s2, loop_i_end          # if i >= M, exit i loop

    # Initialize j = 0
    li $t3, 0                        # $t3 = j

loop_j:
    bge $t3, $s2, loop_j_end          # if j >= M, exit j loop

    # Calculate image_row = start_row + i
    add $t4, $t0, $t2                  # $t4 = image_row = row*s + i

    # Calculate image_col = start_col + j
    add $t5, $t1, $t3                  # $t5 = image_col = col*s + j

    # Calculate image_index = image_row * P + image_col
    mul $t6, $t4, $s4                  # $t6 = image_row * P
    add $t6, $t6, $t5                  # $t6 = image_row * P + image_col
    sll $t6, $t6, 2                    # $t6 = byte offset = (image_row * P + image_col) * 4

    # Load image[start_row + i][start_col + j]
    la $a0, padded_image               # Base address of padded_image
    add $a0, $a0, $t6                  # Address of image[start_row + i][start_col + j]
    lwc1 $f0, 0($a0)                   # $f0 = image[start_row + i][start_col + j]

    # Calculate kernel_index = i * M + j
    mul $t7, $t2, $s2                  # $t7 = i * M
    add $t7, $t7, $t3                  # $t7 = i * M + j
    sll $t7, $t7, 2                    # $t7 = byte offset = (i * M + j) * 4

    # Load kernel[i][j]
    la $a1, kernel                     # Base address of kernel
    add $a1, $a1, $t7                  # Address of kernel[i][j]
    lwc1 $f2, 0($a1)                   # $f2 = kernel[i][j]

    # Multiply image * kernel and accumulate
    mul.s $f3, $f0, $f2                # $f3 = image * kernel
    add.s $f4, $f4, $f3                # sum += image * kernel

    # Increment j
    addi $t3, $t3, 1
    j loop_j

loop_j_end:
    # Increment i
    addi $t2, $t2, 1
    j loop_i

loop_i_end:
    # Calculate out_index = row * output_size + col
    mul $t8, $s6, $s5                  # $t8 = row * output_size
    add $t8, $t8, $s7                  # $t8 = row * output_size + col
    sll $t8, $t8, 2                    # $t8 = byte offset = (row * output_size + col) * 4

    # Store sum into out[row][col]
    la $a2, out                        # Base address of out
    add $a2, $a2, $t8                  # Address of out[row][col]
    swc1 $f4, 0($a2)                   # Store sum into out[row][col]

    # Increment col
    addi $s7, $s7, 1
    j loop_col

next_row_convolution:
    # Increment row
    addi $s6, $s6, 1
    j loop_row

end_convolution:
    j out_to_out_put                      	# Jump to exit after convolution
#---------------------------End Convolution--------------------------#

#---------------------------out to out_put--------------------------#
out_to_out_put:
    # Copy out to out_put
    la $t0, out            # Load base address of out
    la $t1, out_put        # Load base address of out_put
    li $t2, 196            # Number of elements to copy
    li $t3, 0              # Loop counter

copy_loop:
    beq $t3, $t2, copy_done    # If counter == 196, exit loop

    lwc1 $f0, 0($t0)            # Load float from out
    swc1 $f0, 0($t1)            # Store float to out_put

    addi $t0, $t0, 4            # Move to next word in out
    addi $t1, $t1, 4            # Move to next float in out_put
    addi $t3, $t3, 1            # Increment counter
    j copy_loop

copy_done:
    j Out_put
#---------------------------End out to out_put--------------------------#

#---------------------------Out_put--------------------------#
Out_put:
# Open the file
    la $a0, output_filename   # File name
    li $a1, 1                 # Open mode: write-only
    li $v0, 13                # Syscall for opening a file
    syscall
    move $s2, $v0             # Save the file descriptor
    
    la $s0, out_put               # Load address of out_put
    li $t0, 0                     # Initialize loop counter to 0
    lw $t1, output_size                     # Loop for 8 elements
    
loop:
    bge $t0, $t1, close_file  	 # Exit loop if t0 >= t1
    l.s $f0, ($s0)               # Load float from out_put
    la $a0, buffer
    jal clear_buffer             # Clear buffer before conversion
    
    mov.s $f12, $f0              # Prepare float for conversion
    jal float_to_string          # Convert float to string and store in buffer
    
    # Initialize pointer to buffer
    la $t6, buffer        # $t0 points to buffer
    li $t7, 0             # $t1 is the counter

count_loop:
    lb $t2, 0($t6)        # Load byte from buffer
    beqz $t2, end_count   # If byte is null, end loop
    addi $t7, $t7, 1      # Increment counter
    addi $t6, $t6, 1      # Move to next byte
    j count_loop

end_count:
    move $a2, $t7         # Set a2 to counter value

    # Write the buffer to the file up to null
    move $a0, $s2         # File descriptor
    la $a1, buffer        # Address of the buffer
    li $v0, 15            # Syscall for writing to a file
    syscall
    
    addi $t0, $t0, 1             # Increment loop counter
    
    bge $t0, $t1, here  	 # Skip last space
    
    # Write a space
    move $a0, $s2             # File descriptor
    la $a1, space             # Address of the space character
    li $a2, 1                 # Write one character
    li $v0, 15                # Syscall for writing to a file
    syscall
here:
    addi $s0, $s0, 4             # Move to next float in out_put
    
    j loop                       # Repeat the loop

clear_buffer:
    li $t9, 0                    # Initialize byte counter
    move $t8, $a0                # Copy buffer address to $t8
clear_loop:
    sb $zero, ($t8)              # Clear the buffer byte by byte
    addi $t8, $t8, 1
    addi $t9, $t9, 1
    blt $t9, 100, clear_loop      # Clear 20 bytes in buffer
    jr $ra

float_to_string:
    move $t2, $a0                # Buffer pointer
    li $s1, 0               	 # Initialize the neg flag to 0
    # Check if negative
    l.s $f2, zero_float
    c.lt.s $f12, $f2 		  #if $f12 < 0.0 
    bc1f handle_positive

    # Handle negative and < 0.05 number
    addi $t2, $t2, 1
    neg.s $f12, $f12             # Make the number positive
    
    # Get integer part
    cvt.w.s $f2, $f12            # Convert float to integer
    cvt.s.w $f4, $f2             # Convert back to float with .0
    
    # Get fractional part
    sub.s $f3, $f12, $f4         # Get fractional part
    
    l.s $f5, ten_float           # Load 10.0 into $f5
    mul.s $f3, $f3, $f5          # Multiply fractional part by 10
    
    # Check if fractional part is >= 0.5 after multiplying
    l.s $f6, half_float          # Load 0.5 into $f6
    c.lt.s $f3, $f6              # Compare if the fractional part < 0.5
    bc1f handle_negative_number  # If it's not, skip rounding
    
    
    # Special case: round small values (like -0.01, -0.02, -0.03) to 0.0
    li $t3, '0'                  # Store '0' in the buffer
    sb $t3, ($t2)
    addi $t2, $t2, 1
    li $t3, '.'                  # Store '.' in the buffer
    sb $t3, ($t2)
    addi $t2, $t2, 1
    li $t3, '0'                  # Store second '0' in the buffer
    sb $t3, ($t2)
    addi $t2, $t2, 1
    # Add null terminator to end of string
    sb $zero, ($t2)
    
    jr $ra
    
handle_negative_number:
    move $t2, $a0             # Reset buffer pointer
    # Set flag
    li $s1, 1       		# Set flag to 1

    # Handle negative number
    li $t3, '-'                  # Store '-' in the buffer
    sb $t3, ($t2)
    addi $t2, $t2, 1

handle_positive:
    # Get integer part
    cvt.w.s $f2, $f12            # Convert float to integer
    mfc1 $t4, $f2                # Move integer part to $t4
    cvt.s.w $f4, $f2             # Convert back to float with .0
    
    # Convert integer part to string (ASCII)
    li $t5, 10                   # Set divisor for conversion to string
    move $t6, $t4                # Copy integer part to $t6
    li $t7, 0                    # Reset byte counter
    la $t9, buffer+80            # Temporary buffer for digits
int_to_str:
    div $t6, $t5                 # Divide $t6 by 10
    mfhi $t8                     # Remainder is the next digit
    mflo $t6                     # Quotient is the next value to divide
    addi $t8, $t8, '0'           # Convert digit to ASCII
    sb $t8, 0($t9)               # Store the digit in buffer
    addi $t9, $t9, -1            # Move buffer pointer backward
    addi $t7, $t7, 1
    bnez $t6, int_to_str         # Continue dividing until quotient is 0
    
    # Copy digits to buffer in correct order
    addi $t9, $t9, 1             # Adjust pointer to first valid digit
copy_digits:
    lb $t8, 0($t9)
    sb $t8, ($t2)
    addi $t2, $t2, 1
    addi $t9, $t9, 1
    subi $t7, $t7, 1
    bgez $t7, copy_digits
    
    addi $t2, $t2, -1            # Backtrack to last digit
    
    # Add decimal point
    li $t3, '.'
    sb $t3, ($t2)
    addi $t2, $t2, 1
    
    # Get fractional part
    sub.s $f3, $f12, $f4         # Get fractional part
    
    l.s $f5, ten_float           # Load 10.0 into $f5
    mul.s $f3, $f3, $f5          # Multiply fractional part by 10

    # Check if fractional part is >= 0.5 after multiplying
    l.s $f6, half_float          # Load 0.5 into $f6
    c.lt.s $f3, $f6              # Compare if the fractional part < 0.5
    bc1f round_up                # If it's not, skip rounding

round_down:
    # If fractional part < 0.5, round down (store integer part)
    cvt.w.s $f3, $f3             # Convert fractional part to integer
    mfc1 $t4, $f3                # Store rounded fractional part in $t4
    addi $t4, $t4, '0'           # Convert to ASCII
    sb $t4, ($t2)                # Store rounded fractional digit
    j continue_rounding

round_up:
    # If fractional part >= 0.5, round up by adding 0.5 to the integer part
    add.s $f3, $f3, $f6          # Add 0.5 to the fractional part
    
#handle if $f3 >= 10.0 here
    l.s $f5, ten_float           # Load 10.0 into $f5
    c.lt.s $f3, $f5              # Compare if $f3 < 10.0
    bc1f handle_overflow         # If $f3 < 10.0, skip overflow handling

    cvt.w.s $f3, $f3             # Convert to integer again
    mfc1 $t4, $f3                # Store rounded fractional part in $t4
    addi $t4, $t4, '0'           # Convert to ASCII
    sb $t4, ($t2)                # Store rounded fractional digit
    j continue_rounding
    
handle_overflow:
    
    # Fractional part overflowed to 10.0 or more
    addi $t4, $t4, 1             # Increment integer part

    # Reset buffer pointer and clear buffer
    move $t2, $a0                # Reset buffer pointer
    # Clear buffer inline
    li $t9, 0                    # Initialize byte counter
    move $t8, $a0                # Copy buffer address to $t8
clear_overflow_buffer:
    sb $zero, ($t8)              # Clear the buffer byte by byte
    addi $t8, $t8, 1
    addi $t9, $t9, 1
    blt $t9, 100, clear_overflow_buffer

    beq $s1, 1, add_negative_sign
    j convert_to_string          # If flag is not 1, skip adding '-'
    
add_negative_sign:
    # Handle negative number
    li $t3, '-'                  # Store '-' in the buffer
    sb $t3, ($t2)
    addi $t2, $t2, 1

convert_to_string:
    # Convert new integer part to string (ASCII)
    li $t5, 10                   # Set divisor
    move $t6, $t4                # Copy integer part to $t6
    li $t7, 0                    # Reset byte counter
    la $t9, buffer+80            # Temporary buffer for digits

int_to_str_overflow:
    div $t6, $t5                 # Divide $t6 by 10
    mfhi $t8                     # Remainder is next digit
    mflo $t6                     # Quotient for next iteration
    addi $t8, $t8, '0'           # Convert to ASCII
    sb $t8, 0($t9)               # Store digit in buffer
    addi $t9, $t9, -1            # Move buffer pointer backward
    addi $t7, $t7, 1
    bnez $t6, int_to_str_overflow

    # Copy digits to buffer in correct order
    addi $t9, $t9, 1             # Adjust pointer
copy_digits_overflow:
    lb $t8, 0($t9)
    sb $t8, ($t2)
    addi $t2, $t2, 1
    addi $t9, $t9, 1
    subi $t7, $t7, 1
    bgez $t7, copy_digits_overflow
    
    addi $t2, $t2, -1
    
    # Add decimal point
    li $t3, '.'
    sb $t3, ($t2)
    addi $t2, $t2, 1

    # Set fractional digit to '0'
    li $t4, '0'
    sb $t4, ($t2)
    addi $t2, $t2, 1
    
continue_rounding:
    addi $t2, $t2, 1             # Move pointer after fractional digit
    
    # Add null terminator to end of string
    sb $zero, ($t2)
    
    jr $ra

close_file:
    # Close the file
    move $a0, $s2             # File descriptor
    li $v0, 16                # Syscall for closing a file
    syscall
#---------------------------End Out_put--------------------------#
exit:
	#Exit
	li      $v0, 10  	# Syscall 10: exit
    	syscall