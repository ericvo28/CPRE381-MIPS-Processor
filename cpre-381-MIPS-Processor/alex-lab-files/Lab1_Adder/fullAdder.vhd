-- This module implements a full adder using basic logic operations
-- Inputs: X and Y are the 1-bit numbers to be added
-- Input: Cin represents the carry-in from the lower bit's addition
-- Outputs: Sum indicates the computed sum for this bit
-- Output: Cout is the carry-out to be passed to the next significant bit

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity fullAdder is
    Port ( X : in STD_LOGIC;
           Y : in STD_LOGIC;
           Cin : in STD_LOGIC;
           Sum : out STD_LOGIC;
           Cout : out STD_LOGIC);
end fullAdder;

architecture Behavioral of fullAdder is
begin
    -- Executing the full addition process
    Sum <= X XOR Y XOR Cin;  -- Determine the sum output
    Cout <= (X AND Y) OR (Y AND Cin) OR (X AND Cin);  -- Calculate the carry output
end Behavioral;

