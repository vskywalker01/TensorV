library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.CACHE_PARAMETERS.ALL;
use work.CONTROL_PARAMETERS.ALL; 
use work.MEMORY_PARAMETERS.ALL; 
use work.PE_MATRIX_PARAMETERS.ALL;
use IEEE.NUMERIC_STD.ALL;

entity L1_caches is
    Port (
        clk:                    in STD_LOGIC; 
        reset:                  in STD_LOGIC; 
    
        instruction_request:    in STD_LOGIC; 
        instruction_address:    in STD_LOGIC_VECTOR(MEMORY_ADDRESS_SPACE-1 downto 0); 
        instruction_valid:      out STD_LOGIC; 
        instruction_out:        out STD_LOGIC_VECTOR(INSTRUCTION_SIZE-1 downto 0);
        
        data_request:           in STD_LOGIC; 
        data_address:           in STD_LOGIC_VECTOR(MEMORY_ADDRESS_SPACE-1 downto 0);
        data_write:             in STD_LOGIC;                
        data_valid:             out STD_LOGIC; 
        data_out:               out STD_LOGIC_VECTOR(DATA_SIZE-1 downto 0); 
        data_in:                in STD_LOGIC_VECTOR(DATA_SIZE-1 downto 0);
        
        weight_request:         in STD_LOGIC; 
        weight_address:         in STD_LOGIC_VECTOR(MEMORY_ADDRESS_SPACE-1 downto 0);
        weight_valid:           out STD_LOGIC; 
        weight_out:             out STD_LOGIC_VECTOR(DATA_SIZE-1 downto 0)
        
    );
end L1_caches;

architecture Behavioral of L1_caches is
    component L1_cache is 
        Port (
            clka:   in STD_LOGIC;
            ena:    in STD_LOGIC;
            wea:    in STD_LOGIC_VECTOR(0 downto 0);
            addra:  in STD_LOGIC_VECTOR(L1_BLOCK_ID_BITS-1 downto 0);
            douta:  out STD_LOGIC_VECTOR(L1_BLOCK_SIZE-1 downto 0);
            dina:   in STD_LOGIC_VECTOR(L1_BLOCK_SIZE-1 downto 0)
        );
    end component;
    
    type CACHE_STATUS is (VALID,DRAM_READ_REQUEST,DRAM_WRITE_REQUEST,READ,INVALID);
           
    signal instruction_block_status:                    CACHE_STATUS; 
    signal instruction_bram_en:                         STD_LOGIC; 
    signal instruction_block_id:                        STD_LOGIC_VECTOR(L1_BLOCK_ID_BITS-1 downto 0);
    signal instruction_block, instruction_bram_out:     STD_LOGIC_VECTOR(L1_BLOCK_SIZE-1 downto 0);
    

    signal weight_block_status:                         CACHE_STATUS;
    signal weight_bram_en:                              STD_LOGIC;
    signal weight_block_id:                             STD_LOGIC_VECTOR(L1_BLOCK_ID_BITS-1 downto 0);
    signal weight_block,weight_bram_out:                STD_LOGIC_VECTOR(L1_BLOCK_SIZE-1 downto 0);
    
    signal data_block_status:                           CACHE_STATUS;
    signal data_bram_en:                                STD_LOGIC; 
    signal data_bram_wr:                                STD_LOGIC;  
    signal data_block_id:                               STD_LOGIC_VECTOR(L1_BLOCK_ID_BITS-1 downto 0);
    signal data_block,data_bram_out:                    STD_LOGIC_VECTOR(L1_BLOCK_SIZE-1 downto 0);
    
begin
    
    instruction_cache: L1_cache
        port map (
            clka => clk,
            ena => instruction_bram_en,
            wea(0) => '0',
            addra => instruction_address(MEMORY_ADDRESS_L1_ID_MSB downto MEMORY_ADDRESS_L1_ID_LSB), 
            douta => instruction_bram_out,
            dina => (others => '0')
        );
    weight_cache: L1_cache
        port map (
            clka => clk,
            ena => weight_bram_en,
            wea(0) => '0',
            addra => weight_address(MEMORY_ADDRESS_L1_ID_MSB downto MEMORY_ADDRESS_L1_ID_LSB), 
            douta => weight_bram_out,
            dina => (others => '0')
        );
    activation_cache: L1_cache
        port map (
            clka => clk,
            ena => data_bram_en,
            wea(0) => data_bram_wr,
            addra => data_block_id, 
            douta => data_bram_out,
            dina => data_block
        );
        
    valid_process:  process (clk) is 
        variable offset_msb: INTEGER;
        variable offset_lsb: INTEGER; 
    begin 
        if (rising_edge(clk)) then
            if (reset = '1') then 
                instruction_block_status <= INVALID;
                instruction_block_id <= (others => '0');
                instruction_valid <= '0';
                instruction_bram_en <= '0';
                
                
                weight_block_status <= INVALID;
                weight_block_id <= (others => '0');
                weight_valid <= '0';
                weight_bram_en <= '0';
                
                data_block_status <= INVALID;
                data_block_id <= (others => '0');
                data_valid <= '0';
                data_bram_en <= '0';
                data_bram_wr <= '0';
                
            else             
                if (instruction_request = '1') then 
                    case instruction_block_status is 
                        when INVALID => 
                            instruction_valid <= '0';
                            instruction_block_status <= DRAM_READ_REQUEST; 
                            instruction_block_id <= instruction_address(MEMORY_ADDRESS_L1_ID_MSB downto MEMORY_ADDRESS_L1_ID_LSB);
                            instruction_bram_en <= '1';
                            
                        when VALID => 
                            if ( instruction_address(MEMORY_ADDRESS_L1_ID_MSB downto MEMORY_ADDRESS_L1_ID_LSB) = instruction_block_id) then 
                                offset_lsb := to_integer(UNSIGNED(instruction_address(MEMORY_ADDRESS_OFFSET_MSB downto MEMORY_ADDRESS_OFFSET_LSB)))*8;
                                offset_msb := offset_lsb+INSTRUCTION_SIZE-1;
                                instruction_valid <= '1'; 
                                instruction_out <= instruction_block(offset_msb downto offset_lsb);
                            else 
                                instruction_valid <= '0';
                                instruction_block_status <= DRAM_READ_REQUEST; 
                                instruction_block_id <= instruction_address(MEMORY_ADDRESS_L1_ID_MSB downto MEMORY_ADDRESS_L1_ID_LSB);
                                instruction_bram_en <= '1';
                            end if; 
                            
                        when DRAM_READ_REQUEST => 
                            instruction_valid <= '0';
                            
                            instruction_block_status <= READ; 
                            instruction_bram_en <= '0';
                            
                        when READ => 
                            instruction_valid <= '0';
                            instruction_block_status <= VALID; 
                            instruction_block <= instruction_bram_out;
                            instruction_bram_en <= '0';
                            
                        when others => 
                            instruction_valid <= '0';
                            instruction_block_status <= INVALID;
                            instruction_bram_en <= '0';
                     end case; 
                end if; 
                
                if (weight_request = '1') then 
                    case weight_block_status is 
                        when INVALID => 
                            weight_valid <= '0';
                            weight_block_status <= DRAM_READ_REQUEST; 
                            weight_block_id <= weight_address(MEMORY_ADDRESS_L1_ID_MSB downto MEMORY_ADDRESS_L1_ID_LSB);
                            weight_bram_en <= '1';
                            
                        when VALID => 
                            if (weight_address(MEMORY_ADDRESS_L1_ID_MSB downto MEMORY_ADDRESS_L1_ID_LSB) = weight_block_id) then 
                                offset_lsb := to_integer(UNSIGNED(weight_address(MEMORY_ADDRESS_OFFSET_MSB downto MEMORY_ADDRESS_OFFSET_LSB)))*8;
                                offset_msb := offset_lsb+DATA_SIZE-1;
                                weight_valid <= '1'; 
                                weight_out <= weight_block(offset_msb downto offset_lsb);
                            else 
                                weight_valid <= '0';
                                weight_block_status <= DRAM_READ_REQUEST; 
                                weight_block_id <= weight_address(MEMORY_ADDRESS_L1_ID_MSB downto MEMORY_ADDRESS_L1_ID_LSB);
                                weight_bram_en <= '1';
                            end if; 
                            
                        when DRAM_READ_REQUEST => 
                            weight_valid <= '0';
                            
                            weight_block_status <= READ; 
                            weight_bram_en <= '0';
                            
                        when READ => 
                            weight_valid <= '0';
                            weight_block_status <= VALID; 
                            weight_block <= weight_bram_out;
                            weight_bram_en <= '0';
                            
                        when others => 
                            weight_valid <= '0';
                            weight_block_status <= INVALID;
                            weight_bram_en <= '0';
                     end case; 
                end if; 
 
                if (data_request = '1') then 
                    case data_block_status is 
                        when INVALID => 
                            data_valid <= '0';
                            data_block_status <= DRAM_READ_REQUEST; 
                            data_block_id <= data_address(MEMORY_ADDRESS_L1_ID_MSB downto MEMORY_ADDRESS_L1_ID_LSB);
                            data_bram_en <= '1';
                            data_bram_wr <= '0';
                            
                        when VALID => 
                            if (data_address(MEMORY_ADDRESS_L1_ID_MSB downto MEMORY_ADDRESS_L1_ID_LSB) = data_block_id) then 
                                offset_lsb := to_integer(UNSIGNED(data_address(MEMORY_ADDRESS_OFFSET_MSB downto MEMORY_ADDRESS_OFFSET_LSB)))*8;
                                offset_msb := offset_lsb+DATA_SIZE-1;
                                data_valid <= '1'; 
                                if (data_write = '0') then  
                                    data_out <= data_block(offset_msb downto offset_lsb);
                                else 
                                    data_block(offset_msb downto offset_lsb) <= data_in;
                                end if; 
                            else 
                                data_valid <= '0';
                                data_block_status <= DRAM_WRITE_REQUEST; 
                                
                                data_bram_wr <= '1';
                                data_bram_en <= '1';
                            end if; 
                        when DRAM_WRITE_REQUEST => 
                            data_block_id <= data_address(MEMORY_ADDRESS_L1_ID_MSB downto MEMORY_ADDRESS_L1_ID_LSB);
                            data_bram_wr <= '0';
                            data_bram_en <= '1';
                        
                        when DRAM_READ_REQUEST => 
                            data_valid <= '0';
                            data_block_status <= READ; 
                            data_bram_en <= '0';
                            
                        when READ => 
                            data_valid <= '0';
                            data_block_status <= VALID; 
                            data_block <= data_bram_out;
                            data_bram_en <= '0';
                        
                        when others => 
                            data_valid <= '0';
                            data_block_status <= INVALID;
                            data_bram_en <= '0';
                     end case; 
                end if; 
            end if;  
        end if; 
    end process;
end Behavioral;
