library IEEE;
use IEEE.std_logic_1164.all;

entity and32bit is

  port(i_A          : in std_logic_vector(31 downto 0);
       i_B          : in std_logic_vector(31 downto 0);
       o_F          : out std_logic_vector(31 downto 0));

end and32bit;

architecture dataflow of and32bit is
begin

  o_F <= i_A and i_B;
  
end dataflow;