-- This module defines a simple 1-bit adder
-- Inputs: A and B are the two 1-bit numbers to be added
-- Input: Cin is the carry input from the previous lower bit addition
-- Outputs: Sum represents the result of the addition
-- Output: Cout is the carry output for the next higher bit

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity Adder is
    Port ( A : in STD_LOGIC;
           B : in STD_LOGIC;
           Cin : in STD_LOGIC;
           Sum : out STD_LOGIC;
           Cout : out STD_LOGIC);
end Adder;

architecture Behavioral of Adder is
begin
    -- Performing the addition operation
    Sum <= A XOR B XOR Cin;  -- Calculate the sum for the current bit
    Cout <= (A AND B) OR (B AND Cin) OR (A AND Cin);  -- Determine the carry out for the next stage
end Behavioral;

