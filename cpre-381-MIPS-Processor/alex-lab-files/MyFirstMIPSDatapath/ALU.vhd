-- ALU Entity
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ALU is
    Port (
        A         : in  std_logic_vector(31 downto 0);
        B         : in  std_logic_vector(31 downto 0);
        nAdd_Sub  : in  std_logic;
        Result    : out std_logic_vector(31 downto 0)
    );
end ALU;

architecture Behavioral of ALU is
begin
    process(A, B, nAdd_Sub)
    begin
        if nAdd_Sub = '0' then
            Result <= std_logic_vector(signed(A) + signed(B));
        else
            Result <= std_logic_vector(signed(A) - signed(B));
        end if;
    end process;
end Behavioral;


