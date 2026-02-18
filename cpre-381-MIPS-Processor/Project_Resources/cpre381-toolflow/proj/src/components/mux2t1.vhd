library IEEE;
use IEEE.std_logic_1164.all;

entity mux2t1 is
  port(
    i_S  : in  std_logic;  -- Select signal
    i_D0 : in  std_logic;  -- Input 0
    i_D1 : in  std_logic;  -- Input 1
    o_O  : out std_logic   -- Output
  );
end mux2t1;

architecture behavior of mux2t1 is
begin
  -- Use a conditional signal assignment to implement the 2:1 MUX
  o_O <= i_D0 when (i_S = '0') else i_D1;
end behavior;
