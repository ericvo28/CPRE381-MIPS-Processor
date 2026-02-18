library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Mux2to1 is
    Port (
        Sel        : in  std_logic;
        In0        : in  std_logic_vector(31 downto 0);
        In1        : in  std_logic_vector(31 downto 0);
        Out_Signal : out std_logic_vector(31 downto 0)
    );
end Mux2to1;

architecture Behavioral of Mux2to1 is
begin
    process(Sel, In0, In1)
    begin
        if Sel = '0' then
            Out_Signal <= In0;
        else
            Out_Signal <= In1;
        end if;
    end process;
end Behavioral;


