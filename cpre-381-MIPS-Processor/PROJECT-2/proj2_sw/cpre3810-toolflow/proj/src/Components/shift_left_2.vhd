-------------------------------------------------------------------------
-- shift_left_2.vhd
-- Description: Shifts a 32-bit input vector left by 2 bits.
-- Author: Alex Pallan
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;  -- For arithmetic operations if needed

entity shift_left_2 is
  port(
    i_Data : in std_logic_vector(31 downto 0);  -- 32-bit input data
    o_Data : out std_logic_vector(31 downto 0)  -- 32-bit output data shifted left by 2
  );
end entity shift_left_2;

architecture behavior of shift_left_2 is
begin
  process(i_Data)
  begin
    -- Shift input data left by 2 bits
    o_Data <= i_Data(29 downto 0) & "00";
  end process;
end architecture behavior;
