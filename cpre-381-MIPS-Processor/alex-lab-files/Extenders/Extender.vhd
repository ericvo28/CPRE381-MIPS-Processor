library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity Extender is
    Port (
        immediate_in : in std_logic_vector(15 downto 0); -- 16-bit input
        ext_type : in std_logic; -- Control bit: '1' for sign extension, '0' for zero extension
        extended_out : out std_logic_vector(31 downto 0) -- 32-bit output
    );
end Extender;

architecture Behavioral of Extender is
begin
    process(immediate_in, ext_type)
    begin
        if ext_type = '1' then
            -- Sign extension
            extended_out <= (immediate_in(15) & immediate_in(15) & immediate_in(15) & immediate_in(15) & immediate_in(15) & immediate_in(15) & immediate_in(15) & immediate_in(15) & 
                             immediate_in(15) & immediate_in(15) & immediate_in(15) & immediate_in(15) & immediate_in(15) & immediate_in(15) & immediate_in(15) & immediate_in(15)) & immediate_in;
        else
            -- Zero extension
            extended_out <= (x"0000" & immediate_in);
        end if;
    end process;
end Behavioral;


