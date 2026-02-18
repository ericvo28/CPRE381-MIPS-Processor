-- 2:1 Multiplexor Entity
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Mux2to1 is
    Port (
        Sel      : in  std_logic;
        In0      : in  std_logic_vector(31 downto 0);
        In1      : in  std_logic_vector(31 downto 0);
        Out_Signal      : out std_logic_vector(31 downto 0)
    );
end Mux2to1;

architecture Behavioral of Mux2to1 is
begin
    Out_Signal <= In0 when Sel = '0' else In1;
end Behavioral;


