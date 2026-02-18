library IEEE;
use IEEE.std_logic_1164.all;
use ieee.numeric_std.all;

entity Extender is

  port(
      signExt : in std_logic;
	i_S          : in std_logic_vector(15 downto 0);
       o_S          : out std_logic_vector(31 downto 0));

end Extender;

architecture dataflow of Extender is
  signal msb : std_logic;
  signal output : std_logic_vector(31 downto 0);

begin
msb <= i_S(15);
process(signExt, msb)
  begin
	case signExt is 
		when '1' => 
			case msb is 
				when '0' => output(31 downto 16) <= x"0000";
				when '1' => output(31 downto 16) <= x"FFFF";
				when others => null; 
			end case;
		when '0' => output(31 downto 16) <= x"0000";
		when others => null;
	end case;
end process; 
			
			
		  
    output(15 downto 0) <= i_S(15 downto 0);

    o_S <= output;
end dataflow;