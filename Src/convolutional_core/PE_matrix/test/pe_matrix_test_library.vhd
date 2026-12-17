library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.PE_MATRIX_PARAMETERS.ALL;

package pe_matrix_test_library is
    type SAMPLE_MATRIX is array (natural range <>,natural range <>) of INTEGER; 

    type CURRENT_MEMORY_CONTROLLER_STATUS is (IDLE, INPUT_LOADING, BIAS_LOADING, OUTPUT_UNLOADING);
    type CURRENT_MATRIX_STATUS is (IDLE,LOADING,COMPUTING,UNLOADING,LOADING_UNLOADING);

    ----- ACTIVATIONS -----
    constant SMALL_ACTIVATION1_SIZE_X: INTEGER := 5;
    constant SMALL_ACTIVATION1_SIZE_Y: INTEGER := 5;
    constant SMALL_ACTIVATION1: SAMPLE_MATRIX(0 to SMALL_ACTIVATION1_SIZE_X-1, 0 to SMALL_ACTIVATION1_SIZE_Y-1) := (
       (1,  2,  0,  -1, 3),
       (4,  0,  2,  -3, 1),
       (-2, 1,  3,  0,  4),
       (0,  -3, 1,  2, -1),
       (3,  1,  -2, 0,  2)
    );
    
    constant MEDIUM_ACTIVATION1_SIZE_X:    INTEGER := 10;
    constant MEDIUM_ACTIVATION1_SIZE_Y:    INTEGER := 10;
    constant MEDIUM_ACTIVATION1: SAMPLE_MATRIX(0 to MEDIUM_ACTIVATION1_SIZE_X-1, 0 to MEDIUM_ACTIVATION1_SIZE_Y-1) := (
        (3, 7, -4, 12, -1, 9, 3, 6, -8, 15),
        (11, -2, 6, 14, 0, 7, -5, 3, 10, -1),
        (-7, 5, 13, -2, 8, 1, 6, 11, -3, 4),
        (2, 8, -6, 10, 4, -3, 7, 1, 6, 12),
        (15, -1, 7, -8, 2, 11, 4, 9, -5, 3),
        (-3, 6, 12, 1, 9, 4, -7, 2, 8, 14),
        (8, -5, 1, 7, 13, 3, 6, -2, 4, 11),
        (-9, 3, 8, 10, -4, 6, 1, 12, 5, 2),
        (5, 11, -2, 7, 3, 9, 4, -6, 8, 1),
        (12, 0, 6, -8, 5, 2, 8, 3, -1, 7)
    );
    
    constant LARGE_ACTIVATION1_SIZE_X:   INTEGER := 15;
    constant LARGE_ACTIVATION1_SIZE_Y:   INTEGER := 15;
    constant LARGE_ACTIVATION1: SAMPLE_MATRIX(0 to LARGE_ACTIVATION1_SIZE_X-1, 0 to LARGE_ACTIVATION1_SIZE_Y-1) := (
       (-24,  37, -56,  89,  12, -43,  67, -18,  45, -32,  78, -91, 103, -21,  54),
       ( 72, -19,  48, -35,  61,  -7,  83, -14,  29, -51,  36, -76,  94, -42,  16),
       (-63,  28, -49,  87,  33, -11,  75, -16,  21, -47,  58, -88,  99, -13,  38),
       ( 14, -41,  52, -68,  30,  -9,  81, -10,  34, -72,  43, -65,  95, -23,  57),
       (-36,  22, -44,  85,  11, -15,  70,  -8,  46, -39,  69, -77, 102, -25,  31),
       ( 55, -12,  39, -58,  76,  -3,  84, -17,  23, -53,  42, -66,  93, -20,  50),
       (-11,  40, -46,  82,  18,  -5,  71, -13,  26, -38,  51, -74,  98, -27,  35),
       ( 64,  -9,  33, -60,  54,  -2,  79, -19,  37, -44,  49, -70,  92, -29,  41),
       (-28,  51, -34,  86,  15,  -6,  68, -21,  25, -40,  56, -67,  97, -24,  32),
       ( 39, -16,  47, -55,  62,  -1,  80, -20,  24, -45,  48, -69,  91, -30,  53),
       (-42,  31, -38,  81,  10,  -8,  66, -15,  27, -41,  59, -63,  96, -26,  36),
       ( 20, -48,  50, -73,  58,  -4,  78, -22,  22, -43,  52, -64,  90, -31,  44),
       (-25,  35, -41,  84,   7,  -9,  74, -12,  28, -37,  55, -62,  95, -22,  40),
       ( 46, -10,  43, -59,  65,  -2,  82, -18,  20, -42,  50, -68,  89, -28,  33),
       (-30,  44, -36,  83,  16,  -7,  67, -21,  23, -39,  57, -61,  94, -23,  38)
    );
    
    ------ KERNELS ------
    constant SMALL_KERNEL1_SIZE_X: INTEGER := 3;
    constant SMALL_KERNEL1_SIZE_Y: INTEGER := 3;
    constant SMALL_KERNEL1: SAMPLE_MATRIX(0 to SMALL_KERNEL1_SIZE_X-1, 0 to SMALL_KERNEL1_SIZE_Y-1) := (
        ( 1,    0,   -1),
        ( 2,    1,    0),
        ( -1,   2,    1)
    );
    
    
    constant SMALL_KERNEL2_SIZE_X:    INTEGER := 3;
    constant SMALL_KERNEL2_SIZE_Y:    INTEGER := 3;
    constant SMALL_KERNEL2: SAMPLE_MATRIX(0 to SMALL_KERNEL2_SIZE_X-1, 0 to SMALL_KERNEL2_SIZE_Y-1) := (
        (-1, 0, 1),
        (-2, 0, 2),
        (-3, 0, 3)
    );
    
    constant LARGE_KERNEL1_SIZE_X:     INTEGER := 8; 
    constant LARGE_KERNEL1_SIZE_Y:     INTEGER := 8; 
    constant LARGE_KERNEL1: SAMPLE_MATRIX(0 to LARGE_KERNEL1_SIZE_X-1, 0 to LARGE_KERNEL1_SIZE_Y-1) := (
        (-12,  18, -24,   7,  -9,  15, -11,   6),
        ( 13, -17,  22,  -5,  10,  -8,  14, -19),
        (-20,  16, -21,   9,  -4,  12, -15,   7),
        ( 19, -14,  23, -12,   6, -10,  18,  -8),
        (-11,  15, -22,   8, -13,   9, -16,   5),
        ( 17,  -9,  20,  -7,  11, -14,  13,  -6),
        (-18,  21, -25,   4,  -8,  11, -12,  10),
        ( 14,  -6,  19, -11,   7, -15,  10,  -3)
    );
    
    ------ BIAS AND RESULTS ------
    
    constant CONV_S1S1_STRIDE1_RESULT_SIZE_X:   INTEGER := 3; 
    constant CONV_S1S1_STRIDE1_RESULT_SIZE_Y:   INTEGER := 3;
    constant CONV_S1S1_STRIDE1:                 INTEGER := 1;
    constant CONV_S1S1_STRIDE1_REQUANTIZATION:  INTEGER := 0;
    constant CONV_S1S1_STRIDE1_BIAS: SAMPLE_MATRIX(0 to  CONV_S1S1_STRIDE1_RESULT_SIZE_X-1, 0 to  CONV_S1S1_STRIDE1_RESULT_SIZE_Y-1) := (
       (-1, 2,  -3),
       (-1, 2,  -3),
       (-1, 2,  -3)
    );
    constant CONV_S1S1_STRIDE1_RESULT: SAMPLE_MATRIX(0 to CONV_S1S1_STRIDE1_RESULT_SIZE_X-1, 0 to CONV_S1S1_STRIDE1_RESULT_SIZE_Y-1) := (
        ( 15, 12, 0),
        ( 0, 17,  6),
        ( 0, 0,  4)
    );
    
    constant CONV_M1S2_STRIDE1_RESULT_SIZE_X:   INTEGER := 8; 
    constant CONV_M1S2_STRIDE1_RESULT_SIZE_Y:   INTEGER := 8;    
    constant CONV_M1S2_STRIDE1:                 INTEGER := 1;
    constant CONV_M1S2_STRIDE1_REQUANTIZATION:  INTEGER := 0;
    constant CONV_M1S2_STRIDE1_RESULT: SAMPLE_MATRIX(0 to CONV_M1S2_STRIDE1_RESULT_SIZE_X-1, 0 to CONV_M1S2_STRIDE1_RESULT_SIZE_Y-1) := (
        (43, 16,  0,  0,  0, 19,  0,  0),
        (11,  8, 14,  0,  0, 28,  0, 15),
        ( 0,  0,  0, 34, 10, 12,  0,  0),
        (21,  0,  0, 34,  0,  0, 26, 35),
        ( 1, 19, 25, 13,  0,  0, 15, 57),
        (52, 40,  0,  0,  0,  6, 23,  8),
        ( 6, 14,  3,  0,  6,  0, 18, 14),
        ( 0,  0,  0, 30, 16,  0,  0, 16)
    );

    constant CONV_L1L1_STRIDE2_RESULT_SIZE_X:   INTEGER := 4; 
    constant CONV_L1L1_STRIDE2_RESULT_SIZE_Y:   INTEGER := 4;    
    constant CONV_L1L1_STRIDE2:                 INTEGER := 2;
    constant CONV_L1L1_STRIDE2_REQUANTIZATION:  INTEGER := 8;
    constant CONV_L1L1_STRIDE2_BIAS: SAMPLE_MATRIX(0 to CONV_L1L1_STRIDE2_RESULT_SIZE_X-1, 0 to CONV_L1L1_STRIDE2_RESULT_SIZE_Y-1) := (
       (-32, 16, -48, 57),
       ( 21, -19, 76, -35),
       (-13, 88, -42, 6),
       (45, -27, 33, -8)
    );
    constant CONV_L1L1_STRIDE2_RESULT: SAMPLE_MATRIX(0 to CONV_L1L1_STRIDE2_RESULT_SIZE_X-1, 0 to CONV_L1L1_STRIDE2_RESULT_SIZE_Y-1) := (
        ( 88,   69,   4,  0),
        ( 86,   71,  11,   0),
        ( 85,  74,   12,   0),
        ( 85,   72,  14,   2)
    );
    
    ------ PROCEDURES AND HELPER FUNCTIONS ------ 
    
    procedure load_input_buffers( 
        constant activation_y_size:      in INTEGER := 0;
        constant activation_x_size:      in INTEGER := 0;
        constant weight_y_size:          in INTEGER := 0;
        constant weight_x_size:          in INTEGER := 0;
        constant activation_matrix:      in SAMPLE_MATRIX;
        constant weight_matrix:          in SAMPLE_MATRIX; 
        
        signal clk:                         in STD_LOGIC;
        signal matrix_buffers_control_bus:  out MATRIX_BUFFERS_CONTROL_INTERFACE;
        signal matrix_buffers_weight_bus:   out MATRIX_WEIGHTS_DATA_INTERFACE;
        signal matrix_buffers_data_bus:     out MATRIX_ACTIVATIONS_DATA_INTERFACE    
    );
    
    procedure load_bias_buffers( 
        constant conv_shifts_x:             in INTEGER := 0; 
        constant conv_shifts_y:             in INTEGER := 0; 
        constant conv_stride:               in INTEGER := 1;
        constant bias_matrix:               in SAMPLE_MATRIX;
        
        signal clk:                         in STD_LOGIC;
        signal matrix_buffers_control_bus:  out MATRIX_BUFFERS_CONTROL_INTERFACE;
        signal matrix_buffers_data_bus:     out MATRIX_ACTIVATIONS_DATA_INTERFACE   
    );
    
    procedure check_output_buffers(
        constant conv_shifts_x:             in INTEGER := 0; 
        constant conv_shifts_y:             in INTEGER := 0; 
        constant conv_stride:               in INTEGER := 1;
        constant result_matrix:             in SAMPLE_MATRIX;
        
        signal clk:                         in STD_LOGIC;
        signal matrix_buffers_control_bus:  out MATRIX_BUFFERS_CONTROL_INTERFACE;
        signal matrix_buffers_data_bus:     in MATRIX_ACTIVATIONS_DATA_INTERFACE
    ); 
    
    
    procedure send_matrix_load_command(
        constant activation_y_size:      in INTEGER := 0;
        constant activation_x_size:      in INTEGER := 0;
        constant weight_y_size:          in INTEGER := 0;
        constant weight_x_size:          in INTEGER := 0;
        constant clear_activations:      in STD_LOGIC := '0';
        constant clear_weights:          in STD_LOGIC := '0';

        signal clk:                     in STD_LOGIC;
        signal matrix_control_bus:      out MATRIX_CONTROL_INTERFACE
    );
    
    procedure send_matrix_compute_command(
        constant activation_y_size:      in INTEGER := 0;
        constant activation_x_size:      in INTEGER := 0;
        constant weight_y_size:          in INTEGER := 0;
        constant weight_x_size:          in INTEGER := 0;
        constant conv_shifts_x:          in INTEGER := 0;
        constant conv_shifts_y:          in INTEGER := 0;  
        constant conv_stride:            in INTEGER := 1; 
        
        signal clk:                     in STD_LOGIC;
        signal matrix_control_bus:      out MATRIX_CONTROL_INTERFACE
    ); 
    
    
    procedure send_matrix_unload_command(
        constant activation_y_size:      in INTEGER := 0;
        constant activation_x_size:      in INTEGER := 0;
        constant weight_y_size:          in INTEGER := 0;
        constant weight_x_size:          in INTEGER := 0;
        constant conv_shifts_x:          in INTEGER := 0;
        constant conv_shifts_y:          in INTEGER := 0;  
        constant conv_stride:            in INTEGER := 1; 
        constant load_bias:              in STD_LOGIC := '0'; 
        constant requantization_shift:   in INTEGER := 0;
        
        signal clk:                     in STD_LOGIC;
        signal matrix_control_bus:      out MATRIX_CONTROL_INTERFACE
    ); 
    
    procedure send_matrix_init_command(
        signal clk:                     in STD_LOGIC;
        signal matrix_control_bus:      out MATRIX_CONTROL_INTERFACE
    ); 
    
    procedure wait_until_matrix_ready(
        signal clk:                     in STD_LOGIC;
        signal matrix_status_bus:       in MATRIX_STATUS_INTERFACE
    );
    
    procedure wait_until_input_buffers_ready(
        signal clk:                     in STD_LOGIC;
        signal matrix_buffers_status_bus:       in MATRIX_BUFFERS_STATUS_INTERFACE
    );
    
end package;

package body PE_MATRIX_TEST_LIBRARY is
    procedure send_matrix_command(
        constant activation_y_size:      in INTEGER := 0;
        constant activation_x_size:      in INTEGER := 0;
        constant weight_y_size:          in INTEGER := 0;
        constant weight_x_size:          in INTEGER := 0;
        constant conv_shifts_x:          in INTEGER := 0;
        constant conv_shifts_y:          in INTEGER := 0;  
        constant conv_stride:            in INTEGER := 1; 
        constant requantization_shift:   in INTEGER := 0;
        constant load_activations:       in STD_LOGIC := '0';
        constant load_weights:           in STD_LOGIC := '0'; 
        constant load_bias:              in STD_LOGIC := '0'; 
        constant clear_activations:      in STD_LOGIC := '0';
        constant clear_weights:          in STD_LOGIC := '0';
        constant command_type:           in STD_LOGIC_VECTOR(MATRIX_COMMAND_SIZE-1 downto 0):= MATRIX_COMMAND_INIT;
        
        signal clk:                     in STD_LOGIC;
        signal matrix_control_bus:      out MATRIX_CONTROL_INTERFACE
    ) is 
        variable conv_stride_vector:    STD_LOGIC_VECTOR(CONV_STRIDE_BITS-1 downto 0);
    
    begin 
        if (conv_stride = 2) then 
            conv_stride_vector := CONV_STRIDE_2;
        elsif (conv_Stride = 4) then 
            conv_stride_vector := CONV_STRIDE_4;
        elsif (conv_stride = 8) then  
            conv_stride_vector := CONV_STRIDE_8;
        else 
            conv_stride_vector := CONV_STRIDE_1;
        end if;
        
        matrix_control_bus(MATRIX_CONTROL_ACTIVATION_SIZE_X_MSB downto MATRIX_CONTROL_ACTIVATION_SIZE_X_LSB) <= STD_LOGIC_VECTOR(to_unsigned(activation_x_size,ACTIVATION_MATRIX_SIZE_BITS));
        matrix_control_bus(MATRIX_CONTROL_ACTIVATION_SIZE_Y_MSB downto MATRIX_CONTROL_ACTIVATION_SIZE_Y_LSB) <= STD_LOGIC_VECTOR(to_unsigned(activation_y_size,ACTIVATION_MATRIX_SIZE_BITS));
        matrix_control_bus(MATRIX_CONTROL_WEIGHT_SIZE_X_MSB downto MATRIX_CONTROL_WEIGHT_SIZE_X_LSB) <= STD_LOGIC_VECTOR(to_unsigned(weight_x_size,WEIGHT_MATRIX_SIZE_BITS));
        matrix_control_bus(MATRIX_CONTROL_WEIGHT_SIZE_Y_MSB downto MATRIX_CONTROL_WEIGHT_SIZE_Y_LSB) <= STD_LOGIC_VECTOR(to_unsigned(weight_y_size,WEIGHT_MATRIX_SIZE_BITS));
        matrix_control_bus(MATRIX_CONTROL_CONV_SHIFTS_X_MSB downto MATRIX_CONTROL_CONV_SHIFTS_X_LSB) <= STD_LOGIC_VECTOR(to_unsigned(conv_shifts_x,CONV_SHIFTS_BITS));
        matrix_control_bus(MATRIX_CONTROL_CONV_SHIFTS_Y_MSB downto MATRIX_CONTROL_CONV_SHIFTS_Y_LSB) <= STD_LOGIC_VECTOR(to_unsigned(conv_shifts_y,CONV_SHIFTS_BITS));
        matrix_control_bus(MATRIX_CONTROL_CONV_STRIDE_X_MSB downto MATRIX_CONTROL_CONV_STRIDE_X_LSB) <= conv_stride_vector;
        matrix_control_bus(MATRIX_CONTROL_CONV_STRIDE_Y_MSB downto MATRIX_CONTROL_CONV_STRIDE_Y_LSB) <= conv_stride_vector;
        matrix_control_bus(MATRIX_CONTROL_REQUANTIZATION_SHIFT_MSB downto MATRIX_CONTROL_REQUANTIZATION_SHIFT_LSB) <= STD_LOGIC_VECTOR(to_unsigned(requantization_shift,REQUANTIZATION_SHIFT_BITS));
        matrix_control_bus(MATRIX_CONTROL_LOAD_ACTIVATIONS_FLAG) <= load_activations;
        matrix_control_bus(MATRIX_CONTROL_LOAD_WEIGHTS_FLAG) <= load_weights;
        matrix_control_bus(MATRIX_CONTROL_LOAD_BIAS_FLAG) <= load_bias;
        matrix_control_bus(MATRIX_CONTROL_CLEAR_ACTIVATIONS_FLAG) <= clear_activations;
        matrix_control_bus(MATRIX_CONTROL_CLEAR_WEIGHTS_FLAG) <= clear_weights;
        matrix_control_bus(MATRIX_CONTROL_COMMAND_VALID) <= '1';
        matrix_control_bus(MATRIX_CONTROL_COMMAND_TYPE_MSB downto MATRIX_CONTROL_COMMAND_TYPE_LSB) <= command_type;
        
        wait until rising_edge(clk);
        
        matrix_control_bus(MATRIX_CONTROL_ACTIVATION_SIZE_X_MSB downto MATRIX_CONTROL_ACTIVATION_SIZE_X_LSB) <= (others => '0');
        matrix_control_bus(MATRIX_CONTROL_ACTIVATION_SIZE_Y_MSB downto MATRIX_CONTROL_ACTIVATION_SIZE_Y_LSB) <= (others => '0');
        matrix_control_bus(MATRIX_CONTROL_WEIGHT_SIZE_X_MSB downto MATRIX_CONTROL_WEIGHT_SIZE_X_LSB) <= (others => '0');
        matrix_control_bus(MATRIX_CONTROL_WEIGHT_SIZE_Y_MSB downto MATRIX_CONTROL_WEIGHT_SIZE_Y_LSB) <= (others => '0');
        matrix_control_bus(MATRIX_CONTROL_CONV_SHIFTS_X_MSB downto MATRIX_CONTROL_CONV_SHIFTS_X_LSB) <= (others => '0');
        matrix_control_bus(MATRIX_CONTROL_CONV_SHIFTS_Y_MSB downto MATRIX_CONTROL_CONV_SHIFTS_Y_LSB) <= (others => '0');
        matrix_control_bus(MATRIX_CONTROL_CONV_STRIDE_X_MSB downto MATRIX_CONTROL_CONV_STRIDE_X_LSB) <= (others => '0');
        matrix_control_bus(MATRIX_CONTROL_CONV_STRIDE_Y_MSB downto MATRIX_CONTROL_CONV_STRIDE_Y_LSB) <= (others => '0');
        matrix_control_bus(MATRIX_CONTROL_REQUANTIZATION_SHIFT_MSB downto MATRIX_CONTROL_REQUANTIZATION_SHIFT_LSB) <= (others => '0');
        matrix_control_bus(MATRIX_CONTROL_LOAD_ACTIVATIONS_FLAG) <= '0';
        matrix_control_bus(MATRIX_CONTROL_LOAD_WEIGHTS_FLAG) <= '0';
        matrix_control_bus(MATRIX_CONTROL_LOAD_BIAS_FLAG) <= '0';
        matrix_control_bus(MATRIX_CONTROL_CLEAR_ACTIVATIONS_FLAG) <= '0';
        matrix_control_bus(MATRIX_CONTROL_CLEAR_WEIGHTS_FLAG) <= '0';
        matrix_control_bus(MATRIX_CONTROL_COMMAND_VALID) <= '0';
        matrix_control_bus(MATRIX_CONTROL_COMMAND_TYPE_MSB downto MATRIX_CONTROL_COMMAND_TYPE_LSB) <= (others => '0');
    end procedure;
    
    -- the send_buffer_command procedure sends a command to the buffer units using its specific format 
    procedure send_buffers_command(
        constant init_activations:               in STD_LOGIC := '0'; 
        constant init_weights:                   in STD_LOGIC := '0'; 
        constant init_outputs:                   in STD_LOGIC := '0'; 
        constant init_bias:                      in STD_LOGIC := '0'; 
        constant add_weight:                     in STD_LOGIC := '0'; 
        constant add_activation:                 in STD_LOGIC := '0'; 
        constant add_bias:                       in STD_LOGIC := '0'; 
        constant add_weight_address:             in INTEGER := 0; 
        constant add_activation_address:         in INTEGER := 0;
        constant add_bias_address:               in INTEGER := 0;  
        constant get_output:                     in STD_LOGIC := '0'; 
        constant get_output_address:             in INTEGER := 0;
        signal matrix_buffers_control_bus:     out MATRIX_BUFFERS_CONTROL_INTERFACE
    ) is 
    begin
        matrix_buffers_control_bus(MATRIX_BUFFERS_ACTIVATIONS_INIT) <= init_activations;
        matrix_buffers_control_bus(MATRIX_BUFFERS_WEIGHTS_INIT) <= init_weights;
        matrix_buffers_control_bus(MATRIX_BUFFERS_OUTPUTS_INIT) <= init_outputs;
        matrix_buffers_control_bus(MATRIX_BUFFERS_BIAS_INIT) <= init_bias;             
        if (add_weight = '1') then 
            for i in 0 to (WEIGHT_LINES)-1 loop 
                if (i = add_weight_address) then 
                    matrix_buffers_control_bus(MATRIX_BUFFERS_ADD_WEIGHTS_LSB+i) <= '1';
                else 
                    matrix_buffers_control_bus(MATRIX_BUFFERS_ADD_WEIGHTS_LSB+i) <= '0';
                end if;
            end loop; 
        else
            matrix_buffers_control_bus(MATRIX_BUFFERS_ADD_WEIGHTS_MSB downto MATRIX_BUFFERS_ADD_WEIGHTS_LSB) <= (others => '0');
        end if; 
        
        if (add_activation = '1') then 
            for i in 0 to (ACTIVATION_LINES)-1 loop 
                if (i = add_activation_address) then 
                    matrix_buffers_control_bus(MATRIX_BUFFERS_ADD_ACTIVATIONS_LSB+i) <= '1';
                else 
                    matrix_buffers_control_bus(MATRIX_BUFFERS_ADD_ACTIVATIONS_LSB+i) <= '0';
                end if;
            end loop; 
        else
            matrix_buffers_control_bus(MATRIX_BUFFERS_ADD_ACTIVATIONS_MSB downto MATRIX_BUFFERS_ADD_ACTIVATIONS_LSB) <= (others => '0');
        end if; 
        
        if (add_bias = '1') then 
            for i in 0 to (ACCUMULATION_LINES)-1 loop 
                if (i = add_bias_address) then 
                    matrix_buffers_control_bus(MATRIX_BUFFERS_ADD_BIAS_LSB+i) <= '1';
                else 
                    matrix_buffers_control_bus(MATRIX_BUFFERS_ADD_BIAS_LSB+i) <= '0';
                end if;
            end loop; 
        else
            matrix_buffers_control_bus(MATRIX_BUFFERS_ADD_BIAS_MSB downto MATRIX_BUFFERS_ADD_BIAS_LSB) <= (others => '0');
        end if; 
        
        if (get_output = '1') then 
            for i in 0 to (ACCUMULATION_LINES)-1 loop 
                if (i = get_output_address) then 
                    matrix_buffers_control_bus(MATRIX_BUFFERS_GET_OUTPUTS_LSB+i) <= '1';
                else 
                    matrix_buffers_control_bus(MATRIX_BUFFERS_GET_OUTPUTS_LSB+i) <= '0';
                end if;
            end loop; 
        else
            matrix_buffers_control_bus(MATRIX_BUFFERS_GET_OUTPUTS_MSB downto MATRIX_BUFFERS_GET_OUTPUTS_LSB) <= (others => '0');
        end if;      
    end procedure; 
    
    
    procedure send_matrix_load_command(
        constant activation_y_size:      in INTEGER := 0;
        constant activation_x_size:      in INTEGER := 0;
        constant weight_y_size:          in INTEGER := 0;
        constant weight_x_size:          in INTEGER := 0;
        constant clear_activations:      in STD_LOGIC := '0';
        constant clear_weights:          in STD_LOGIC := '0';

        signal clk:                     in STD_LOGIC;
        signal matrix_control_bus:      out MATRIX_CONTROL_INTERFACE
    ) is 
    begin 
        send_matrix_command(
            activation_y_size => activation_y_size,
            activation_x_size => activation_x_size, 
            weight_x_size => weight_x_size,
            weight_y_size => weight_y_size, 
            load_activations => '1',
            load_weights => '1', 
            load_bias => '0', 
            clear_activations => '1', 
            clear_weights => '1', 
            command_type => MATRIX_COMMAND_LOAD,
            matrix_control_bus => matrix_control_bus,
            clk => clk
        );
    end procedure; 
    
    procedure send_matrix_compute_command(
        constant activation_y_size:      in INTEGER := 0;
        constant activation_x_size:      in INTEGER := 0;
        constant weight_y_size:          in INTEGER := 0;
        constant weight_x_size:          in INTEGER := 0;
        constant conv_shifts_x:          in INTEGER := 0;
        constant conv_shifts_y:          in INTEGER := 0;  
        constant conv_stride:            in INTEGER := 1; 
        
        signal clk:                     in STD_LOGIC;
        signal matrix_control_bus:      out MATRIX_CONTROL_INTERFACE
    ) is     
    begin
        send_matrix_command(
            activation_y_size => activation_y_size,
            activation_x_size => activation_x_size, 
            weight_x_size => weight_x_size,
            weight_y_size => weight_y_size, 
            conv_shifts_x => conv_shifts_x,
            conv_shifts_y => conv_shifts_y,
            conv_stride => conv_stride,  
            command_type => MATRIX_COMMAND_COMPUTE,
            matrix_control_bus => matrix_control_bus,
            clk => clk
        );
    end procedure; 
    
    procedure send_matrix_unload_command(
        constant activation_y_size:      in INTEGER := 0;
        constant activation_x_size:      in INTEGER := 0;
        constant weight_y_size:          in INTEGER := 0;
        constant weight_x_size:          in INTEGER := 0;
        constant conv_shifts_x:          in INTEGER := 0;
        constant conv_shifts_y:          in INTEGER := 0;  
        constant conv_stride:            in INTEGER := 1; 
        constant load_bias:              in STD_LOGIC := '0'; 
        constant requantization_shift:   in INTEGER := 0;
        
        signal clk:                     in STD_LOGIC;
        signal matrix_control_bus:      out MATRIX_CONTROL_INTERFACE
    ) is 
    begin 
        send_matrix_command(
            activation_y_size => activation_y_size,
            activation_x_size => activation_x_size, 
            weight_x_size => weight_x_size,
            weight_y_size => weight_y_size, 
            conv_shifts_x => conv_shifts_x,
            conv_shifts_y => conv_shifts_y,
            conv_stride => conv_stride,  
            load_bias => load_bias, 
            requantization_shift => requantization_shift,
            command_type => MATRIX_COMMAND_UNLOAD,
            matrix_control_bus => matrix_control_bus,
            clk => clk
        );
    end procedure; 
    
    procedure send_matrix_init_command(
        signal clk:                     in STD_LOGIC;
        signal matrix_control_bus:      out MATRIX_CONTROL_INTERFACE
    ) is 
    begin 
        send_matrix_command(
            command_type => MATRIX_COMMAND_INIT,
            matrix_control_bus => matrix_control_bus,
            clk => clk
        );
    end procedure; 
    
    procedure load_input_buffers( 
        constant activation_y_size:      in INTEGER := 0;
        constant activation_x_size:      in INTEGER := 0;
        constant weight_y_size:          in INTEGER := 0;
        constant weight_x_size:          in INTEGER := 0;
        constant activation_matrix:      in SAMPLE_MATRIX;
        constant weight_matrix:          in SAMPLE_MATRIX; 
        
        signal clk:                         in STD_LOGIC;
        signal matrix_buffers_control_bus:  out MATRIX_BUFFERS_CONTROL_INTERFACE;
        signal matrix_buffers_weight_bus:   out MATRIX_WEIGHTS_DATA_INTERFACE;
        signal matrix_buffers_data_bus:     out MATRIX_ACTIVATIONS_DATA_INTERFACE    
    ) is 
    begin 
        for r in 0 to (activation_x_size)-1 loop 
            for c in 0 to (activation_y_size)-1 loop        
                if (c < weight_y_size and r < weight_x_size) then 
                    matrix_buffers_weight_bus <= STD_LOGIC_VECTOR(TO_SIGNED(weight_matrix(r,c),DATA_SIZE));
                    matrix_buffers_data_bus <= STD_LOGIC_VECTOR(TO_SIGNED(activation_matrix(r,c),DATA_SIZE));  
                    send_buffers_command(
                          add_activation => '1',
                          add_weight => '1',
                          add_activation_address => r, 
                          add_weight_address => r, 
                          matrix_buffers_control_bus => matrix_buffers_control_bus
                    );
                else
                    matrix_buffers_data_bus <= STD_LOGIC_VECTOR(TO_SIGNED(activation_matrix(r,c),DATA_SIZE));  
                    send_buffers_command(
                          add_activation => '1',
                          add_activation_address => r, 
                          matrix_buffers_control_bus => matrix_buffers_control_bus
                    );
                end if; 
                wait until rising_edge(clk);
            end loop; 
        end loop; 
        send_buffers_command(
              matrix_buffers_control_bus => matrix_buffers_control_bus
        );
    end procedure; 
    
    procedure load_bias_buffers( 
        constant conv_shifts_x:             in INTEGER := 0; 
        constant conv_shifts_y:             in INTEGER := 0; 
        constant conv_stride:               in INTEGER := 1;
        constant bias_matrix:               in SAMPLE_MATRIX;
        
        signal clk:                         in STD_LOGIC;
        signal matrix_buffers_control_bus:  out MATRIX_BUFFERS_CONTROL_INTERFACE;
        signal matrix_buffers_data_bus:     out MATRIX_ACTIVATIONS_DATA_INTERFACE    
    ) is 
    begin 
        for r in 0 to (conv_shifts_x)-1 loop 
            for c in 0 to (conv_shifts_y)-1 loop        
                matrix_buffers_data_bus <= STD_LOGIC_VECTOR(TO_SIGNED(bias_matrix(r,c),DATA_SIZE));
                send_buffers_command(
                      add_bias => '1',
                      add_bias_address => r*conv_stride, 
                      matrix_buffers_control_bus => matrix_buffers_control_bus
                );
                wait until rising_edge(clk);
            end loop; 
        end loop; 
        send_buffers_command(
              matrix_buffers_control_bus => matrix_buffers_control_bus
        );
    end procedure; 
    
    procedure check_output_buffers(
        constant conv_shifts_x:             in INTEGER := 0; 
        constant conv_shifts_y:             in INTEGER := 0; 
        constant conv_stride:               in INTEGER := 1;
        constant result_matrix:             in SAMPLE_MATRIX;
        
        signal clk:                         in STD_LOGIC;
        signal matrix_buffers_control_bus:  out MATRIX_BUFFERS_CONTROL_INTERFACE;
        signal matrix_buffers_data_bus:     in MATRIX_ACTIVATIONS_DATA_INTERFACE
    ) is 
        variable error_counter:   INTEGER := 0;
    begin   
    
        report "Checking results for " 
            & integer'image(conv_shifts_x) 
            & "x"
            & integer'image(conv_shifts_y) 
            & " result matrix"
        severity warning; 
        for r in 0 to (conv_shifts_x)-1 loop
            send_buffers_command(
                get_output => '1',
                get_output_address => r*conv_stride,
                matrix_buffers_control_bus => matrix_buffers_control_bus
            );
            wait until rising_edge(clk);
            
            for c in 0 to (conv_shifts_y)-1 loop 
                wait until rising_edge(clk);
                if not(matrix_buffers_data_bus = STD_LOGIC_VECTOR(TO_SIGNED(result_matrix(r,c),DATA_SIZE))) then 
                    report "Result mismatch ("
                        & integer'image(r)
                        & ","
                        & integer'image(c)
                        & ") \n Expected " 
                        & integer'image(result_matrix(r,c)) 
                        & ", got "
                        & integer'image(to_integer(SIGNED(matrix_buffers_data_bus))) 
                    severity error; 
                    error_counter := error_counter +1;
                end if;            
            end loop; 
        end loop;
        send_buffers_command(
              matrix_buffers_control_bus => matrix_buffers_control_bus
        );
        if (error_counter = 0) then 
            report "All results are correct :)";
        else 
            report "Found  "
                & integer'image(error_counter) 
                & " mismatches :("
            severity error;
        end if;
    end procedure; 
    
    procedure wait_until_matrix_ready(
        signal clk:                     in STD_LOGIC;
        signal matrix_status_bus:       in MATRIX_STATUS_INTERFACE
    ) is
        variable matrix_ready: STD_LOGIC;
         
    begin 
--        matrix_ready := '1';
--        while (matrix_ready = '1') loop 
--            matrix_ready := '1';
--            for i in 0 to ACCUMULATION_LINES-1 loop 
--                matrix_ready := matrix_ready and matrix_status_bus(MATRIX_STATUS_LINES_READY_LSB+i);
--            end loop;
--            wait until rising_edge(clk);
--        end loop;
        for i in 0 to 5 loop 
            wait until rising_edge(clk); 
        end loop;

        matrix_ready := '0';
        while (matrix_ready = '0') loop 
            matrix_ready := '1';
            for i in 0 to ACCUMULATION_LINES-1 loop 
                matrix_ready := matrix_ready and matrix_status_bus(MATRIX_STATUS_LINES_READY_LSB+i);
            end loop;
            wait until rising_edge(clk);
        end loop;
    end procedure;
    
        
    procedure wait_until_input_buffers_ready(
        signal clk:                     in STD_LOGIC;
        signal matrix_buffers_status_bus:       in MATRIX_BUFFERS_STATUS_INTERFACE
    )is
        variable activations_ready: STD_LOGIC;
        variable weights_ready: STD_LOGIC;
    begin 
        activations_ready := '1';
        weights_ready := '1';
        while (activations_ready = '1' and weights_ready = '1') loop 
            activations_ready := '1';
            weights_ready := '1';
            for i in 0 to WEIGHT_LINES-1 loop 
                weights_ready := weights_ready and matrix_buffers_status_bus(MATRIX_BUFFERS_STATUS_WEIGHTS_READY_LSB+i);
            end loop;
            for i in 0 to ACTIVATION_LINES-1 loop 
                activations_ready := activations_ready and matrix_buffers_status_bus(MATRIX_BUFFERS_STATUS_ACTIVATIONS_READY_LSB+i);
            end loop;
            wait until rising_edge(clk);
        end loop;

        activations_ready := '0';
        weights_ready := '0';
        while (activations_ready = '0' and weights_ready = '0') loop 
            activations_ready := '1';
            weights_ready := '1';
            for i in 0 to WEIGHT_LINES-1 loop 
                weights_ready := weights_ready and matrix_buffers_status_bus(MATRIX_BUFFERS_STATUS_WEIGHTS_READY_LSB+i);
            end loop;
            for i in 0 to ACTIVATION_LINES-1 loop 
                activations_ready := activations_ready and matrix_buffers_status_bus(MATRIX_BUFFERS_STATUS_ACTIVATIONS_READY_LSB+i);
            end loop;
            wait until rising_edge(clk);
        end loop;
    end procedure;
    
end package body;

