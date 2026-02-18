-------------------------------------------------------------------------
-- Christian Alicea
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


library IEEE;
use IEEE.std_logic_1164.all;

entity NbitAdder is
  generic(N : integer := 32); -- Generic of type integer for input/output data width. Default value is 32.
  port(i_Cin          : in std_logic;
       i_A            : in std_logic_vector(N-1 downto 0);
       i_B            : in std_logic_vector(N-1 downto 0);
       o_S            : out std_logic_vector(N-1 downto 0);
       o_Cout         : out std_logic);

end NbitAdder;

architecture structural of NbitAdder is

  component fullAdder is
  port(i_A          : in std_logic;
       i_B          : in std_logic;
       i_Cin	    : in std_logic;
       o_S          : out std_logic;
       o_Cout       : out std_logic);
  end component;

  signal c_C         : std_logic_vector(N downto 0);
	
begin

  c_C(0) <= i_Cin;
  -- Instantiate N mux instances.
  G_NBit_ADDER: for i in 0 to N-1 generate
    AdderI: fullAdder port map(i_A      => i_A(i),      -- All instances share the same select input.
       			       i_B      => i_B(i),  -- ith instance's data 0 input hooked up to ith data 0 input.
          		       i_Cin    => c_C(i),  -- ith instance's data 1 input hooked up to ith data input.
             		       o_S      => o_S(i),
			       o_Cout   => c_C(i + 1));

  end generate G_NBit_ADDER;


  
  
end structural;