-------------------------------------------------------------------------
-- Christian Alicea
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


library IEEE;
use IEEE.std_logic_1164.all;

entity NbitAddSub is
  generic(N : integer := 32); -- Generic of type integer for input/output data width. Default value is 32.
  port(addsub         : in std_logic;
       i_A            : in std_logic_vector(31 downto 0);
       i_B            : in std_logic_vector(31 downto 0);
       o_S            : out std_logic_vector(31 downto 0);
       o_Cout         : out std_logic);

end NbitAddSub;

architecture structural of NbitAddSub is

  component fullAdder is
  port(i_A          : in std_logic;
       i_B          : in std_logic;
       i_Cin	    : in std_logic;
       o_S          : out std_logic;
       o_Cout       : out std_logic);
  end component;

  component mux2t1_N
  port(i_S          : in std_logic;
       i_D0         : in std_logic_vector(31 downto 0);
       i_D1         : in std_logic_vector(31 downto 0);
       o_O          : out std_logic_vector(31 downto 0));
  end component;

  component invg
    port(i_A          : in std_logic;
         o_F          : out std_logic);
  end component;

  signal c_C         : std_logic_vector(32 downto 0);
  signal s_B         : std_logic_vector(31 downto 0);
  signal s_D         : std_logic_vector(31 downto 0);
	
begin

  c_C(0) <= addsub;

    mux1: mux2t1_N
    port MAP(i_S               => addsub,
             i_D0              => i_B,
             i_D1              => s_B,
             o_O               => s_D);
  -- Instantiate N mux instances.
  G_NBit_ADDER: for i in 0 to 31 generate

    invert1: invg
    port MAP(i_A          => i_B(i),
             o_F          => s_B(i));


    AdderI: fullAdder port map(i_A      => i_A(i),      -- All instances share the same select input.
       			       i_B      => s_D(i),  -- ith instance's data 0 input hooked up to ith data 0 input.
          		       i_Cin    => c_C(i),  -- ith instance's data 1 input hooked up to ith data input.
             		       o_S      => o_S(i),
			       o_Cout   => c_C(i + 1));

  end generate G_NBit_ADDER;


  
  
end structural;