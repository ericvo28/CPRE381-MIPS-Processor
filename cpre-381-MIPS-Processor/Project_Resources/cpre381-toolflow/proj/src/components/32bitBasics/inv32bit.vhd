library IEEE;
use IEEE.std_logic_1164.all;

entity inv32bit is

  port(i_A          : in std_logic_vector(31 downto 0);
       o_F          : out std_logic_vector(31 downto 0));

end inv32bit;

architecture dataflow of inv32bit is
begin

  o_F <= not i_A;
  
end dataflow;
