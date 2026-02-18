
library IEEE;
use IEEE.std_logic_1164.all;

entity bitShift8 is
    port(
        i_I  : in std_logic_vector(31 downto 0);  -- Data in
        i_D  : in std_logic;                      -- Direction: 0 = Left, 1 = Right
        i_A  : in std_logic;                      -- Type: 0 = logic, 1 = arithmetic
        i_en : in std_logic;                      -- Enables shifting
        o_O  : out std_logic_vector(31 downto 0)  -- Data out
    );
end bitShift8;

architecture behavioral of bitShift8 is

begin
	process(i_I, i_D, i_A, i_en)
begin
        if i_en = '1' then                                              -- only shifts if enabled
                if i_D = '1' then                                       -- Right shift when 1
                        if i_A = '1' then                               -- Arithmetic shift when 1
                                o_O(31 downto 24) <= (others => i_I(31)); 
				o_O(23 downto 0) <= i_I(31 downto 8);
                        else                                            -- else logical shift when 0
                                o_O(31 downto 24) <= (others => '0'); 
                                o_O(23 downto 0) <= i_I(31 downto 8);
                        end if;
                else                                                    -- else shifts left when 0
                        o_O(31 downto 8) <= i_I(23 downto 0);
                        o_O(7 downto 0) <= (others => '0');                  -- Don't need to differentiate between Arithmetic and Logical because it doesn't matter when shifting left
                end if;
        else
                o_O <= i_I;                                              -- No shift
        end if;
end process;
end behavioral;