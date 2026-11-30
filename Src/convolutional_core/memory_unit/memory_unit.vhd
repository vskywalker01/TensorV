library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.MEMORY_PARAMETERS.ALL;
use work.PE_MATRIX_PARAMETERS.ALL;
use IEEE.NUMERIC_STD.ALL;

entity memory_unit is
    Port (
        clk:            STD_LOGIC; 
        reset:          STD_LOGIC;
    
        control_in:     in  MEMORY_CONTROLLER_CONTROL_INTERFACE;
        status_out:     out MEMORY_CONTROLLER_STATUS_INTERFACE; 
        
        matrix_buffer_control_out:  out MATRIX_BUFFERS_CONTROL_INTERFACE;
        matrix_buffer_status_in:    in MATRIX_BUFFERS_STATUS_INTERFACE
                
    );
end memory_unit;

architecture Behavioral of memory_unit is

begin


end Behavioral;
