library IEEE;
use IEEE.std_logic_1164.all;

entity mux3t1 is
  port(
    i_S  : in  std_logic_vector(1 downto 0);  -- Select signal
    i_D0 : in  std_logic;  -- Input 0
    i_D1 : in  std_logic;  -- Input 1
    i_D2 : in  std_logic;
    o_O  : out std_logic   -- Output
  );
end mux3t1;

architecture behavior of mux3t1 is
begin
  -- Use a conditional signal assignment to implement the 2:1 MUX
  process(i_S, i_D0, i_D1, i_D2)
  begin 
	if i_S = "00" then
       		o_O <= i_D0;
        elsif i_S = "01" then
		o_O <= i_D1;
        elsif i_S = "10" then
  		o_O <= i_D2;
        else
		o_O <= i_D0;
        end if;
  end process;
end behavior;