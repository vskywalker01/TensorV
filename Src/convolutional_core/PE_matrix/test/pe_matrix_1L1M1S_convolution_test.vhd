---- PE convolutional core testbench -----
-- This testbench performs the execution of a scheduling of one convolution by sending commands to the convolutional matrix core 

-- By considering the architecture of the convolutional core, the process of computing a convolution is divided in the following steps: 
--  *   input buffers loading phase -> the activation and weight matrices are loaded in the matrix buffers (not the convolutional cores)
--  *   bias buffers loading phase .> the biases, if needed, are loaded in the bias buffers
--  *   matrix loading phase -> the data tontained in the activation/weight buffers are loaded into the PE of the matrix 
--  *   matrix computing phase -> the PEs in the matrix proeed to compute the convolution
--  *   matrix unloading phase -> the results computed by the PEs are transferred into the output buffers 
--  *   output buffers unloading phase -> the results saved in the output buffers are transferred in the output lines.   

-- The matrix unloading phase and the matrix loading phase can be performed at the same time.
-- If we consider the bias and activation input lines as a single bus, we can rewrite the scheduling of the operations in the following order: 

--  buffer units        matrix 
--  Input loading        
--  Bias loading        matrix loading 
--                      matrix computing 
--                      matrix unloading 
--  output unloading    

-- If we schedule the computation of two matrices M1 and M2, we obtain

-- buffer units         matrix 
-- M1 input loading     
-- M1 bias loading      M! matrix loading 
-- M2 input loading     M! matrix computing            
-- M2 bias loading      M1 matrix unloading + M2 matrix loading
-- M1 output unloading  M2 matrix computing
--                      M2 matrix unloading
-- M2 output unloading

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.PE_MATRIX_PARAMETERS.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.PE_MATRIX_TEST_LIBRARY.ALL;

entity pe_matrix_1L1M1S_convolution_test is
--  Port ( );
end pe_matrix_1L1M1S_convolution_test;

architecture Behavioral of pe_matrix_1L1M1S_convolution_test is
component PE_matrix is 
        Port ( 
            clk:                    in STD_LOGIC;  
            reset:                  in STD_LOGIC;                 
            
            matrix_control_bus:              in MATRIX_CONTROL_INTERFACE;
            matrix_status_bus:               out MATRIX_STATUS_INTERFACE;
            
            matrix_buffers_control_bus:       in MATRIX_BUFFERS_CONTROL_INTERFACE; 
            matrix_buffers_status_bus:        out MATRIX_BUFFERS_STATUS_INTERFACE;
            
            weights_data_in:                 in MATRIX_WEIGHTS_DATA_INTERFACE; 
            activations_data_in:             in MATRIX_ACTIVATIONS_DATA_INTERFACE; 
            bias_data_in:                    in MATRIX_BIAS_DATA_INTERFACE; 
            outputs_data_out:                out MATRIX_OUTPUTS_DATA_INTERFACE
        );
    end component;
    
   
    
    -- signal used for interfacing the matrix 
    signal clk, reset: STD_LOGIC;
    signal weights_data_in:                     MATRIX_WEIGHTS_DATA_INTERFACE;
    signal activations_data_in:                 MATRIX_ACTIVATIONS_DATA_INTERFACE;
    signal bias_data_in:                        MATRIX_BIAS_DATA_INTERFACE;
    signal outputs_data_out:                    MATRIX_OUTPUTS_DATA_INTERFACE;
    
    signal matrix_control_bus:                  MATRIX_CONTROL_INTERFACE;
    signal matrix_status_bus:                   MATRIX_STATUS_INTERFACE;
    
    signal matrix_buffers_control_bus:          MATRIX_BUFFERS_CONTROL_INTERFACE; 
    signal matrix_buffers_status_bus:           MATRIX_BUFFERS_STATUS_INTERFACE;
    
    
    signal memory_controller_status:    CURRENT_MEMORY_CONTROLLER_STATUS;
    signal matrix_controller_status:    CURRENT_MATRIX_STATUS;
    
    
begin
    
    matrix: PE_matrix 
        port map (
            clk => clk,  
            reset => reset,               
            
            weights_data_in => weights_data_in,
            activations_data_in => activations_data_in, 
            bias_data_in => bias_data_in, 
            outputs_data_out => outputs_data_out, 
            matrix_control_bus => matrix_control_bus,
            matrix_status_bus => matrix_status_bus,
            matrix_buffers_status_bus => matrix_buffers_status_bus, 
            matrix_buffers_control_bus => matrix_buffers_control_bus
            
        );

    -- clock process 
    clock: process 
    begin 
        loop 
            clk <= '1';
            wait for 5ns; 
            clk <= '0'; 
            wait for 5ns;
        end loop; 
    end process; 

    
    -- the control test process sends commands to the matrix and controls the buffer process 
    control_test_process: process 
    begin  
    
        reset <= '1'; 
        memory_controller_status <= IDLE;
        matrix_controller_status <= IDLE;
        wait until rising_edge(clk);
        wait until rising_edge(clk);
        reset <= '0'; 
        
        -- The process sends an INIT command to initialize the PEs 
        send_matrix_init_command(
            matrix_control_bus => matrix_control_bus,
            clk => clk
        );
        
        --wait_until_matrix_ready(clk => clk, matrix_status_bus => matrix_status_bus);
        
        memory_controller_status <= INPUT_LOADING;
        matrix_controller_status <= IDLE;
        
        load_input_buffers(
            activation_y_size => SMALL_ACTIVATION1_SIZE_X,
            activation_x_size => SMALL_ACTIVATION1_SIZE_Y,
            weight_y_size => SMALL_KERNEL1_SIZE_x,
            weight_x_size => SMALL_KERNEL1_SIZE_Y,
            activation_matrix => SMALL_ACTIVATION1,
            weight_matrix => SMALL_KERNEL1,
            
            clk => clk,
            matrix_buffers_control_bus => matrix_buffers_control_bus,
            matrix_buffers_weight_bus => weights_data_in,
            matrix_buffers_data_bus => activations_data_in   
        );
        

        wait until rising_edge(clk); 
        
        -- When the buffer loading phase is completed, the process sends a LOAD command to move the input data into the PEs and waits
        
        memory_controller_status <= BIAS_LOADING;
        matrix_controller_status <= LOADING;
        
        send_matrix_load_command( 
            activation_x_size => SMALL_ACTIVATION1_SIZE_X,
            activation_y_size => SMALL_ACTIVATION1_SIZE_Y,
            weight_x_size => SMALL_KERNEL1_SIZE_X,
            weight_y_size => SMALL_KERNEL1_SIZE_Y,
            clear_activations => '1',
            clear_weights => '1',
            
            clk => clk, 
            matrix_control_bus => matrix_control_bus
        );
        
        load_bias_buffers(
            conv_shifts_x => CONV_S1S1_STRIDE1_RESULT_SIZE_X,
            conv_shifts_y => CONV_S1S1_STRIDE1_RESULT_SIZE_Y,
            conv_stride => CONV_S1S1_STRIDE1,
            bias_matrix => CONV_S1S1_STRIDE1_BIAS,
            
            clk => clk,
            matrix_buffers_control_bus => matrix_buffers_control_bus,
            matrix_buffers_data_bus => bias_data_in   
        );
        
        -- when the ready signal is received from the input buffers, the process sends a bias load command to the buffer process and sends a 
        -- COMPUTE command to the matrix 
        --wait_until_input_buffers_ready(clk => clk, matrix_buffers_status_bus => matrix_buffers_status_bus);
        
        
        memory_controller_status <= INPUT_LOADING;
        matrix_controller_status <= COMPUTING;
        send_matrix_compute_command( 
            activation_x_size => SMALL_ACTIVATION1_SIZE_X,
            activation_y_size => SMALL_ACTIVATION1_SIZE_Y,
            weight_x_size => SMALL_KERNEL1_SIZE_X,
            weight_y_size => SMALL_KERNEL1_SIZE_Y,
            conv_shifts_x => CONV_S1S1_STRIDE1_RESULT_SIZE_X,
            conv_shifts_y => CONV_S1S1_STRIDE1_RESULT_SIZE_Y,
            conv_stride => CONV_S1S1_STRIDE1,
            
            clk => clk, 
            matrix_control_bus => matrix_control_bus
        );
        
        load_input_buffers(
            activation_y_size => MEDIUM_ACTIVATION1_SIZE_X,
            activation_x_size => MEDIUM_ACTIVATION1_SIZE_Y,
            weight_y_size => SMALL_KERNEL2_SIZE_x,
            weight_x_size => SMALL_KERNEL2_SIZE_Y,
            activation_matrix => MEDIUM_ACTIVATION1,
            weight_matrix => SMALL_KERNEL2,
            
            clk => clk,
            matrix_buffers_control_bus => matrix_buffers_control_bus,
            matrix_buffers_weight_bus => weights_data_in,
            matrix_buffers_data_bus => activations_data_in   
        );
               
 
        --wait_until_matrix_ready(clk => clk, matrix_status_bus => matrix_status_bus);
        --wait_until_input_buffers_ready(clk => clk, matrix_buffers_status_bus => matrix_buffers_status_bus);
        
        -- when the bias buffers and the PEs are ready, the process sends an UNLOAD command to the matrix
        
        memory_controller_status <= IDLE;
        matrix_controller_status <= LOADING_UNLOADING;  
        
        send_matrix_load_command( 
            activation_x_size => MEDIUM_ACTIVATION1_SIZE_X,
            activation_y_size => MEDIUM_ACTIVATION1_SIZE_Y,
            weight_x_size => SMALL_KERNEL2_SIZE_X,
            weight_y_size => SMALL_KERNEL2_SIZE_Y,
            clear_activations => '1',
            clear_weights => '1',
            
            clk => clk, 
            matrix_control_bus => matrix_control_bus
        );
        
        wait until rising_edge(clk);
        
        send_matrix_unload_command( 
            activation_x_size => SMALL_ACTIVATION1_SIZE_X,
            activation_y_size => SMALL_ACTIVATION1_SIZE_Y,
            weight_x_size => SMALL_KERNEL1_SIZE_X,
            weight_y_size => SMALL_KERNEL1_SIZE_Y,
            conv_shifts_x => CONV_S1S1_STRIDE1_RESULT_SIZE_X,
            conv_shifts_y => CONV_S1S1_STRIDE1_RESULT_SIZE_Y,
            conv_stride => CONV_S1S1_STRIDE1,
            load_bias => '1',
            requantization_shift => CONV_S1S1_STRIDE1_REQUANTIZATION,
            
            clk => clk, 
            matrix_control_bus => matrix_control_bus
        );  
        
        -- when the PEs are ready, the process sends a buffer unload command to the buffer process 
        wait_until_input_buffers_ready(clk => clk, matrix_buffers_status_bus => matrix_buffers_status_bus);
        
        wait_until_matrix_ready(clk => clk, matrix_status_bus => matrix_status_bus);
        
        memory_controller_status <= INPUT_LOADING;
        matrix_controller_status <= COMPUTING;
        
        send_matrix_compute_command( 
            activation_x_size => MEDIUM_ACTIVATION1_SIZE_X,
            activation_y_size => MEDIUM_ACTIVATION1_SIZE_Y,
            weight_x_size => SMALL_KERNEL2_SIZE_X,
            weight_y_size => SMALL_KERNEL2_SIZE_Y,
            conv_shifts_x => CONV_M1S2_STRIDE1_RESULT_SIZE_X,
            conv_shifts_y => CONV_M1S2_STRIDE1_RESULT_SIZE_Y,
            conv_stride => CONV_M1S2_STRIDE1,
            
            clk => clk, 
            matrix_control_bus => matrix_control_bus
        );
        
        load_input_buffers(
            activation_y_size => LARGE_ACTIVATION1_SIZE_X,
            activation_x_size => LARGE_ACTIVATION1_SIZE_Y,
            weight_y_size => LARGE_KERNEL1_SIZE_x,
            weight_x_size => LARGE_KERNEL1_SIZE_Y,
            activation_matrix => LARGE_ACTIVATION1,
            weight_matrix => LARGE_KERNEL1,
            
            clk => clk,
            matrix_buffers_control_bus => matrix_buffers_control_bus,
            matrix_buffers_weight_bus => weights_data_in,
            matrix_buffers_data_bus => activations_data_in   
        );
        wait_until_matrix_ready(clk => clk, matrix_status_bus => matrix_status_bus);
        
                
        memory_controller_status <= OUTPUT_UNLOADING;
        matrix_controller_status <= LOADING_UNLOADING;
        send_matrix_load_command( 
            activation_x_size => LARGE_ACTIVATION1_SIZE_X,
            activation_y_size => LARGE_ACTIVATION1_SIZE_Y,
            weight_x_size => LARGE_KERNEL1_SIZE_X,
            weight_y_size => LARGE_KERNEL1_SIZE_Y,
            clear_activations => '1',
            clear_weights => '1',
            
            clk => clk, 
            matrix_control_bus => matrix_control_bus
        );
        
        wait until rising_edge(clk);
        
        send_matrix_unload_command( 
            activation_x_size => MEDIUM_ACTIVATION1_SIZE_X,
            activation_y_size => MEDIUM_ACTIVATION1_SIZE_Y,
            weight_x_size => SMALL_KERNEL2_SIZE_X,
            weight_y_size => SMALL_KERNEL2_SIZE_Y,
            conv_shifts_x => CONV_M1S2_STRIDE1_RESULT_SIZE_X,
            conv_shifts_y => CONV_M1S2_STRIDE1_RESULT_SIZE_Y,
            conv_stride => CONV_M1S2_STRIDE1,
            load_bias => '0',
            requantization_shift => CONV_M1S2_STRIDE1_REQUANTIZATION,
            
            clk => clk, 
            matrix_control_bus => matrix_control_bus
        );        
    
        wait until rising_edge(clk);
        
        check_output_buffers(
            conv_shifts_x => CONV_S1S1_STRIDE1_RESULT_SIZE_X,
            conv_shifts_y => CONV_S1S1_STRIDE1_RESULT_SIZE_Y,
            conv_stride => CONV_S1S1_STRIDE1,
            result_matrix => CONV_S1S1_STRIDE1_RESULT,
            
            clk => clk,
            matrix_buffers_control_bus => matrix_buffers_control_bus,
            matrix_buffers_data_bus => outputs_data_out  
        );        
          
        
        -- when the PEs are ready, the process sends a buffer unload command to the buffer process 
        wait_until_input_buffers_ready(clk => clk, matrix_buffers_status_bus => matrix_buffers_status_bus);
        --wait_until_matrix_ready(clk => clk, matrix_status_bus => matrix_status_bus);
        
        memory_controller_status <= BIAS_LOADING;
        matrix_controller_status <= COMPUTING;
        send_matrix_compute_command( 
            activation_x_size => LARGE_ACTIVATION1_SIZE_X,
            activation_y_size => LARGE_ACTIVATION1_SIZE_Y,
            weight_x_size => LARGE_KERNEL1_SIZE_X,
            weight_y_size => LARGE_KERNEL1_SIZE_Y,
            conv_shifts_x => CONV_L1L1_STRIDE2_RESULT_SIZE_X,
            conv_shifts_y => CONV_L1L1_STRIDE2_RESULT_SIZE_Y,
            conv_stride => CONV_L1L1_STRIDE2,
            
            clk => clk, 
            matrix_control_bus => matrix_control_bus
        );
        
        wait until rising_edge(clk);
        
        load_bias_buffers(
            conv_shifts_x => CONV_L1L1_STRIDE2_RESULT_SIZE_X,
            conv_shifts_y => CONV_L1L1_STRIDE2_RESULT_SIZE_Y,
            conv_stride => CONV_L1L1_STRIDE2,
            bias_matrix => CONV_L1L1_STRIDE2_BIAS,
            
            clk => clk,
            matrix_buffers_control_bus => matrix_buffers_control_bus,
            matrix_buffers_data_bus => bias_data_in   
        );
        wait_until_matrix_ready(clk => clk, matrix_status_bus => matrix_status_bus);
        memory_controller_status <= OUTPUT_UNLOADING;
        matrix_controller_status <= UNLOADING;
    
        send_matrix_unload_command( 
            activation_x_size => LARGE_ACTIVATION1_SIZE_X,
            activation_y_size => LARGE_ACTIVATION1_SIZE_Y,
            weight_x_size => LARGE_KERNEL1_SIZE_X,
            weight_y_size => LARGE_KERNEL1_SIZE_Y,
            conv_shifts_x => CONV_L1L1_STRIDE2_RESULT_SIZE_X,
            conv_shifts_y => CONV_L1L1_STRIDE2_RESULT_SIZE_Y,
            conv_stride => CONV_L1L1_STRIDE2,
            load_bias => '1',
            requantization_shift => CONV_L1L1_STRIDE2_REQUANTIZATION,
            
            clk => clk, 
            matrix_control_bus => matrix_control_bus
        );        
        
        wait until rising_edge(clk);
        
        check_output_buffers(
            conv_shifts_x => CONV_M1S2_STRIDE1_RESULT_SIZE_X,
            conv_shifts_y => CONV_M1S2_STRIDE1_RESULT_SIZE_Y,
            conv_stride => CONV_M1S2_STRIDE1,
            result_matrix => CONV_M1S2_STRIDE1_RESULT,
            
            clk => clk,
            matrix_buffers_control_bus => matrix_buffers_control_bus,
            matrix_buffers_data_bus => outputs_data_out  
        );  
        
        -- when the PEs are ready, the process sends a buffer unload command to the buffer process 

        wait_until_matrix_ready(clk => clk, matrix_status_bus => matrix_status_bus);
        
        memory_controller_status <= OUTPUT_UNLOADING;
        matrix_controller_status <= IDLE;
        
        check_output_buffers(
            conv_shifts_x => CONV_L1L1_STRIDE2_RESULT_SIZE_X,
            conv_shifts_y => CONV_L1L1_STRIDE2_RESULT_SIZE_Y,
            conv_stride => CONV_L1L1_STRIDE2,
            result_matrix => CONV_L1L1_STRIDE2_RESULT,
            
            clk => clk,
            matrix_buffers_control_bus => matrix_buffers_control_bus,
            matrix_buffers_data_bus => outputs_data_out  
        );        
        
        wait;
        
    end process;
end Behavioral;
