library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Ones_Complementor is
    Port (
        A : in  STD_LOGIC_VECTOR(7 downto 0); -- Input vector (modify size as needed)
        Y : out STD_LOGIC_VECTOR(7 downto 0)  -- Output vector
    );
end Ones_Complementor;

architecture Behavioral of Ones_Complementor is
begin
    process(A)
    begin
        -- One's complement: invert each bit of the input vector
        Y <= not A;
    end process;
end Behavioral;
