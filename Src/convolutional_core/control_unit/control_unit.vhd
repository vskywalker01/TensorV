
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL; 
use work.CONTROL_PARAMETERS.ALL;
use work.PE_MATRIX_PARAMETERS.ALL; 
use work.bit_reductors.ALL;

entity control_unit is
    Port ( 
        clk:                    STD_LOGIC; 
        reset:                  STD_LOGIC;
        
        matrix_control_out:     out MATRIX_CONTROL_INTERFACE;
        matrix_status_in:       in MATRIX_STATUS_INTERFACE
        
        --memory_control_out:     MEMORY_CONTROL_INTERFACE; 
        --memory_status_in:       MEMORY_STATUS_INTERFACE
             
    );
end control_unit;

architecture Behavioral of control_unit is

    
    signal matrix_ready:      STD_LOGIC; 
    signal matrix_waiting:    STD_LOGIC; 
    
    signal activation_x_size:   STD_LOGIC_VECTOR(ACTIVATION_MATRIX_SIZE_BITS-1 downto 0);
    signal activation_y_size:   STD_LOGIC_VECTOR(ACTIVATION_MATRIX_SIZE_BITS-1 downto 0);
    signal weight_x_size:       STD_LOGIC_VECTOR(WEIGHT_MATRIX_SIZE_BITS-1 downto 0);
    signal weight_y_size:       STD_LOGIC_VECTOR(WEIGHT_MATRIX_SIZE_BITS-1 downto 0); 
    signal output_x_size:       STD_LOGIC_VECTOR(CONV_SHIFTS_BITS-1 downto 0);
    signal output_y_size:       STD_LOGIC_VECTOR(CONV_SHIFTS_BITS-1 downto 0);
    
    constant INTRUCTION_MEMORY_SIZE_BITS:   INTEGER := 16; 
    signal pc_counter:                      STD_LOGIC_VECTOR(INTRUCTION_MEMORY_SIZE_BITS-1 downto 0);
    signal instruction:                     STD_LOGIC_VECTOR(INSTRUCTION_SIZE-1 downto 0);
    signal instruction_read:                STD_LOGIC; 
    
begin

    matrix_waiting_bits: and_reductor 
        Generic map (
            DATA_SIZE => DEPTH
        )
        Port map (
            data_in => matrix_status_in(MATRIX_STATUS_LINES_READY_MSB downto MATRIX_STATUS_LINES_READY_LSB),
            result => matrix_ready
        );
    matrix_ready_bits: or_reductor 
        Generic map (
            DATA_SIZE => DEPTH
        ) 
        Port map (
            data_in => matrix_status_in(MATRIX_STATUS_LINES_WAITING_MSB downto MATRIX_STATUS_LINES_WAITING_LSB),
            result => matrix_waiting
        );
    
    control: process(clk) is 
    begin 
        if (rising_edge(clk)) then
            if (reset = '1') then 
                
            else 
                if (instruction(INSTRUCTION_COMMAND_MSB downto INSTRUCTION_COMMAND_LSB) = INSTRUCTION_COMMAND_LDM) then
                    matrix_control_out(MATRIX_CONTROL_ACTIVATION_SIZE_X_MSB downto MATRIX_CONTROL_ACTIVATION_SIZE_X_LSB) <= activation_x_size;
                    matrix_control_out(MATRIX_CONTROL_ACTIVATION_SIZE_Y_MSB downto MATRIX_CONTROL_ACTIVATION_SIZE_Y_LSB) <= activation_y_size;
                    matrix_control_out(MATRIX_CONTROL_WEIGHT_SIZE_X_MSB downto MATRIX_CONTROL_WEIGHT_SIZE_X_LSB) <= weight_x_size;
                    matrix_control_out(MATRIX_CONTROL_WEIGHT_SIZE_Y_MSB downto MATRIX_CONTROL_WEIGHT_SIZE_Y_LSB) <= weight_y_size;
                    matrix_control_out(MATRIX_CONTROL_CONV_SHIFTS_X_MSB downto MATRIX_CONTROL_CONV_SHIFTS_X_LSB) <= (others => '0');
                    matrix_control_out(MATRIX_CONTROL_CONV_SHIFTS_Y_MSB downto MATRIX_CONTROL_CONV_SHIFTS_Y_LSB) <= (others => '0');
                    matrix_control_out(MATRIX_CONTROL_CONV_STRIDE_X_MSB downto MATRIX_CONTROL_CONV_STRIDE_X_LSB) <= (others => '0');
                    matrix_control_out(MATRIX_CONTROL_CONV_STRIDE_Y_MSB downto MATRIX_CONTROL_CONV_STRIDE_Y_LSB) <= (others => '0');
                    matrix_control_out(MATRIX_CONTROL_REQUANTIZATION_SHIFT_MSB downto MATRIX_CONTROL_REQUANTIZATION_SHIFT_LSB) <= (others => '0');
                    matrix_control_out(MATRIX_CONTROL_LOAD_ACTIVATIONS_FLAG) <= instruction(INSTRUCTION_ACTIVATION_SCRATCHPAD_LOAD);
                    matrix_control_out(MATRIX_CONTROL_LOAD_WEIGHTS_FLAG) <= instruction(INSTRUCTION_WEIGHT_SCRATCHPAD_LOAD);
                    matrix_control_out(MATRIX_CONTROL_LOAD_BIAS_FLAG) <= '0';
                    matrix_control_out(MATRIX_CONTROL_CLEAR_ACTIVATIONS_FLAG) <= instruction(INSTRUCTION_ACTIVATION_SCRATCHPAD_RESET);
                    matrix_control_out(MATRIX_CONTROL_CLEAR_WEIGHTS_FLAG) <= instruction(INSTRUCTION_WEIGHT_SCRATCHPAD_RESET);
                    matrix_control_out(MATRIX_CONTROL_COMMAND_VALID) <= '1';
                    matrix_control_out(MATRIX_CONTROL_COMMAND_TYPE_MSB downto MATRIX_CONTROL_COMMAND_TYPE_LSB) <= MATRIX_COMMAND_LOAD;
                
                elsif (instruction(INSTRUCTION_COMMAND_MSB downto INSTRUCTION_COMMAND_LSB) = INSTRUCTION_COMMAND_CNV) then
                    output_x_size <= instruction(INSTRUCTION_SIZE1_MSB downto INSTRUCTION_SIZE1_LSB);
                    output_y_size <= instruction(INSTRUCTION_SIZE2_MSB downto INSTRUCTION_SIZE2_LSB);
                 
                    matrix_control_out(MATRIX_CONTROL_ACTIVATION_SIZE_X_MSB downto MATRIX_CONTROL_ACTIVATION_SIZE_X_LSB) <= activation_x_size;
                    matrix_control_out(MATRIX_CONTROL_ACTIVATION_SIZE_Y_MSB downto MATRIX_CONTROL_ACTIVATION_SIZE_Y_LSB) <= activation_y_size;
                    matrix_control_out(MATRIX_CONTROL_WEIGHT_SIZE_X_MSB downto MATRIX_CONTROL_WEIGHT_SIZE_X_LSB) <= weight_x_size;
                    matrix_control_out(MATRIX_CONTROL_WEIGHT_SIZE_Y_MSB downto MATRIX_CONTROL_WEIGHT_SIZE_Y_LSB) <= weight_y_size;
                    matrix_control_out(MATRIX_CONTROL_CONV_SHIFTS_X_MSB downto MATRIX_CONTROL_CONV_SHIFTS_X_LSB) <= instruction(INSTRUCTION_SIZE1_MSB downto INSTRUCTION_SIZE1_LSB);
                    matrix_control_out(MATRIX_CONTROL_CONV_SHIFTS_Y_MSB downto MATRIX_CONTROL_CONV_SHIFTS_Y_LSB) <= instruction(INSTRUCTION_SIZE2_MSB downto INSTRUCTION_SIZE2_LSB);
                    matrix_control_out(MATRIX_CONTROL_CONV_STRIDE_X_MSB downto MATRIX_CONTROL_CONV_STRIDE_X_LSB) <= (others => '0');
                    matrix_control_out(MATRIX_CONTROL_CONV_STRIDE_Y_MSB downto MATRIX_CONTROL_CONV_STRIDE_Y_LSB) <= (others => '0');
                    matrix_control_out(MATRIX_CONTROL_REQUANTIZATION_SHIFT_MSB downto MATRIX_CONTROL_REQUANTIZATION_SHIFT_LSB) <= (others => '0');
                    matrix_control_out(MATRIX_CONTROL_LOAD_ACTIVATIONS_FLAG) <= instruction(INSTRUCTION_ACTIVATION_SCRATCHPAD_LOAD);
                    matrix_control_out(MATRIX_CONTROL_LOAD_WEIGHTS_FLAG) <= instruction(INSTRUCTION_WEIGHT_SCRATCHPAD_LOAD);
                    matrix_control_out(MATRIX_CONTROL_LOAD_BIAS_FLAG) <= '0';
                    matrix_control_out(MATRIX_CONTROL_CLEAR_ACTIVATIONS_FLAG) <= instruction(INSTRUCTION_ACTIVATION_SCRATCHPAD_RESET);
                    matrix_control_out(MATRIX_CONTROL_CLEAR_WEIGHTS_FLAG) <= instruction(INSTRUCTION_WEIGHT_SCRATCHPAD_RESET);
                    matrix_control_out(MATRIX_CONTROL_COMMAND_VALID) <= '1';
                    matrix_control_out(MATRIX_CONTROL_COMMAND_TYPE_MSB downto MATRIX_CONTROL_COMMAND_TYPE_LSB) <= MATRIX_COMMAND_LOAD;
                    
                elsif (instruction(INSTRUCTION_COMMAND_MSB downto INSTRUCTION_COMMAND_LSB) = INSTRUCTION_COMMAND_UDM) then
                elsif (instruction(INSTRUCTION_COMMAND_MSB downto INSTRUCTION_COMMAND_LSB) = INSTRUCTION_COMMAND_LDW) then 
                elsif (instruction(INSTRUCTION_COMMAND_MSB downto INSTRUCTION_COMMAND_LSB) = INSTRUCTION_COMMAND_LDA) then 
                elsif (instruction(INSTRUCTION_COMMAND_MSB downto INSTRUCTION_COMMAND_LSB) = INSTRUCTION_COMMAND_LDB) then 
                elsif (instruction(INSTRUCTION_COMMAND_MSB downto INSTRUCTION_COMMAND_LSB) = INSTRUCTION_COMMAND_STO) then 
                    
                else 
                    
                end if; 
            end if;
        end if; 
    end process;
end Behavioral;
