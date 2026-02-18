library IEEE;
use IEEE.std_logic_1164.all;

entity bitShift16 is
    port(
        i_I  : in std_logic_vector(31 downto 0);  -- Data in
        i_D  : in std_logic;                      -- Direction: 0 = Left, 1 = Right
        i_A  : in std_logic;                      -- Type: 0 = logic, 1 = arithmetic
        i_en : in std_logic;                      -- Enables shifting
        o_O  : out std_logic_vector(31 downto 0)  -- Data out
    );
end bitShift16;

architecture behavioral of bitShift16 is
begin
    process(i_I, i_D, i_A, i_en)
    begin
        if i_en = '1' then
            if i_D = '1' then  -- Right shift
                if i_A = '1' then  -- Arithmetic shift
                    o_O(31 downto 16) <= (others => i_I(31));
                    o_O(15 downto 0) <= i_I(31 downto 16);
                else  -- Logical shift
                    o_O(31 downto 16) <= (others => '0');
                    o_O(15 downto 0) <= i_I(31 downto 16);
                end if;
            else  -- Left shift
                o_O(31 downto 16) <= i_I(15 downto 0);
                o_O(15 downto 0) <= (others => '0');
            end if;
        else
            o_O <= i_I;  -- No shift
        end if;
    end process;
end behavioral;
