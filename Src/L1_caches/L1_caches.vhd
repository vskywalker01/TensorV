library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.CACHE_PARAMETERS.ALL;
use work.CONTROL_PARAMETERS.ALL; 
use work.MEMORY_PARAMETERS.ALL; 
use work.PE_MATRIX_PARAMETERS.ALL;

entity L1_caches is
    Port (
        clk:                    in STD_LOGIC; 
        reset:                  in STD_LOGIC; 
    
        instruction_request:    in STD_LOGIC; 
        instruction_address:    in STD_LOGIC_VECTOR(MEMORY_ADDRESS_SPACE-1 downto 0); 
        instruction_valid:      out STD_LOGIC; 
        instruction_out:        out STD_LOGIC_VECTOR(INSTRUCTION_SIZE downto 0);
        
        data_request:           in STD_LOGIC; 
        data_address:           in STD_LOGIC_VECTOR(MEMORY_ADDRESS_SPACE-1 downto 0);
        data_write:             in STD_LOGIC;                
        data_valid:             out STD_LOGIC; 
        data_out:               out STD_LOGIC_VECTOR(DATA_SIZE downto 0); 
        data_in:                in STD_LOGIC_VECTOR(DATA_SIZE downto 0);
        
        weight_request:         in STD_LOGIC; 
        weight_address:         in STD_LOGIC_VECTOR(MEMORY_ADDRESS_SPACE downto 0);
        weight_valid:           out STD_LOGIC; 
        weight_out:             out STD_LOGIC_VECTOR(DATA_SIZE downto 0)
        
    );
end L1_caches;

architecture Behavioral of L1_caches is
    component L1_cache is 
        Port (
            clka:   in STD_LOGIC;
            ena:    in STD_LOGIC;
            wea:    in STD_LOGIC;
            addra:  in STD_LOGIC_VECTOR(L1_BLOCK_ID_BITS-1 downto 0);
            douta:  out STD_LOGIC_VECTOR(L1_BLOCK_SIZE-1 downto 0);
            dina:   in STD_LOGIC_VECTOR(L1_BLOCK_SIZE-1 downto 0)
        );
    end component;
    
    signal instruction_block_request:           STD_LOGIC;
    signal instruction_block_valid:             STD_LOGIC; 
    signal instruction_block_id:                STD_LOGIC_VECTOR(L1_BLOCK_ID_BITS-1 downto 0);
    signal instruction_block:                   STD_LOGIC_VECTOR(L1_BLOCK_SIZE-1 downto 0);
    
    signal weight_block_request:            STD_LOGIC;
    signal weight_block_valid:              STD_LOGIC; 
    signal weight_block_id:                 STD_LOGIC_VECTOR(L1_BLOCK_ID_BITS-1 downto 0);
    signal weight_block:                    STD_LOGIC_VECTOR(L1_BLOCK_SIZE-1 downto 0);
    
    signal data_block_request:              STD_LOGIC;
    signal data_block_valid:                STD_LOGIC; 
    signal data_block_id:                   STD_LOGIC_VECTOR(L1_BLOCK_ID_BITS-1 downto 0);
    signal data_block:                      STD_LOGIC_VECTOR(L1_BLOCK_SIZE-1 downto 0);
    
begin
    
    instruction_cache: L1_cache
        port map (
            clka => clk,
            ena => instruction_block_request,
            wea => '0',
            addra => instruction_address(MEMORY_ADDRESS_L1_ID_MSB downto MEMORY_ADDRESS_L1_ID_LSB), 
            douta => instruction_block,
            dina => (others => '0')
        );
    weight_cache: L1_cache
        port map (
            clka => clk,
            ena => weight_block_request,
            wea => '0',
            addra => weight_address(MEMORY_ADDRESS_L1_ID_MSB downto MEMORY_ADDRESS_L1_ID_LSB), 
            douta => weight_block,
            dina => (others => '0')
        );
    activation_cache: L1_cache
        port map (
            clka => clk,
            ena => instruction_block_request,
            wea => '0',
            addra => data_address(MEMORY_ADDRESS_L1_ID_MSB downto MEMORY_ADDRESS_L1_ID_LSB), 
            douta => data_block,
            dina => (others => '0')
        );
        
    valid_process:  process (clk) is 
    begin 
        if (rising_edge(clk)) then
            if (reset = '1') then 
                instruction_block_request <= '0';
                instruction_block_valid <= '0'; 
                instruction_block_id <= (others => '0');
                instruction_block <= (others => '0');
                
                weight_block_request <= '0';
                weight_block_valid <= '0'; 
                weight_block_id <= (others => '0');
                weight_block <= (others => '0');
                
                data_block_request <= '0';
                data_block_valid <= '0'; 
                data_block_id <= (others => '0');
                data_block <= (others => '0');
                
            else 
                
            end if;  
        end if; 
    end process;
end Behavioral;
