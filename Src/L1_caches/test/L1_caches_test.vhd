library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.CACHE_PARAMETERS.ALL;
use work.CONTROL_PARAMETERS.ALL; 
use work.MEMORY_PARAMETERS.ALL; 
use work.PE_MATRIX_PARAMETERS.ALL;
use IEEE.NUMERIC_STD.ALL;



entity L1_caches_test is
--  Port ( );
end L1_caches_test;

architecture Behavioral of L1_caches_test is
    component L1_caches is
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
    end component;
    signal clk,reset:   STD_LOGIC; 
    signal instruction_request,data_request,weight_request,data_write:  STD_LOGIC; 
    signal instruction_valid,data_valid,weight_valid:                   STD_LOGIC; 
    signal instruction_address,data_address,weight_address:             STD_LOGIC_VECTOR(MEMORY_ADDRESS_SPACE-1 downto 0);
    signal data_in,data_out,weight_out:                                 STD_LOGIC_VECTOR(DATA_SIZE-1 downto 0);
    signal instruction_out:                                             STD_LOGIC_VECTOR(INSTRUCTION_SIZE-1 downto 0); 
    
begin
    cache: L1_caches
        port map (
            clk => clk, 
            reset => reset, 
            
            instruction_request => instruction_request, 
            data_request => data_request, 
            weight_request => weight_request, 
            data_write => data_write, 
            
            instruction_valid => instruction_valid, 
            data_valid => data_valid, 
            weight_valid => weight_valid, 
            
            instruction_out => instruction_out, 
            data_out => data_out, 
            data_in => data_in, 
            weight_out => weight_out, 
            
            instruction_address => instruction_address,
            data_address => data_address,
            weight_address => weight_address
        ); 

    clock: process is
    begin 
        clk <= '0';
        wait for 5ns; 
        clk <= '1'; 
        wait for 5ns;
    end process;
    
    test: process is 
        variable counter: INTEGER := 0;
    begin 
        reset <= '1'; 
        wait until rising_edge(clk); 
        wait until rising_edge(clk); 
        reset <= '0'; 
        
        for i in 0 to 32 loop 
            instruction_address <= STD_LOGIC_VECTOR(to_unsigned(counter,MEMORY_ADDRESS_SPACE));
            instruction_request <= '1'; 
            counter := counter + 4;
            
            wait until rising_edge(clk);
                
            while (instruction_valid='0') loop
                wait until rising_edge(clk);
            end loop ; 
        end loop; 
        
        instruction_request <= '0'; 
        counter := 0; 
        
        wait until rising_edge(clk); 

        for i in 0 to 127 loop 
            weight_address <= STD_LOGIC_VECTOR(to_unsigned(counter,MEMORY_ADDRESS_SPACE));
            weight_request <= '1'; 
            counter := counter + 1;
            
            wait until rising_edge(clk);
                
            while (weight_valid='0') loop
                wait until rising_edge(clk);
            end loop ; 
        end loop; 
        
        weight_request <= '0'; 
        
        wait;
       
    end process;

end Behavioral;
