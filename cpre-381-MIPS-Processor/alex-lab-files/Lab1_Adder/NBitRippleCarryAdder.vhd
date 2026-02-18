-- This module defines an N-bit ripple carry adder by chaining 1-bit full adders
-- Generic Parameter: N sets the width of the adder, allowing flexible bit-width addition
-- Inputs: A and B are N-bit numbers to be added
-- Input: Cin represents the initial carry-in for the least significant bit
-- Outputs: Sum provides the N-bit result of the addition
-- Output: Cout indicates the final carry-out from the most significant bit

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity NBitRippleCarryAdder is
    Generic ( N : integer := 4 );  -- Configurable bit-width for the adder
    Port ( A : in STD_LOGIC_VECTOR (N-1 downto 0);
           B : in STD_LOGIC_VECTOR (N-1 downto 0);
           Cin : in STD_LOGIC;
           Sum : out STD_LOGIC_VECTOR (N-1 downto 0);
           Cout : out STD_LOGIC);
end NBitRippleCarryAdder;

architecture Behavioral of NBitRippleCarryAdder is
    signal C : STD_LOGIC_VECTOR (N downto 0);  -- Internal carry signal, accommodating carry propagation
begin
    C(0) <= Cin;  -- Initial carry-in assignment

    -- Generating the N-bit adder using a loop to create full adder instances
    gen: for i in 0 to N-1 generate
        FA: entity work.fullAdder
            port map (
                X => A(i),
                Y => B(i),
                Cin => C(i),
                Sum => Sum(i),
                Cout => C(i+1)
            );
    end generate;

    Cout <= C(N);  -- Providing the final carry-out
end Behavioral;

