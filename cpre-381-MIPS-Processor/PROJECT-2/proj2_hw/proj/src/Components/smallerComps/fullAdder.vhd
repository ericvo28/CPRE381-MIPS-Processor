-------------------------------------------------------------------------
-- Christian Alicea
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- fullAdder.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains an implementation of a 1-bit full adder.
--
--
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity fullAdder is

  port(i_A          : in std_logic;
       i_B          : in std_logic;
       i_Cin	    : in std_logic;
       o_S          : out std_logic;
       o_Cout       : out std_logic);

end fullAdder;

architecture structure of fullAdder is

  component andg2
    port(i_A          : in std_logic;
         i_B          : in std_logic;
         o_F          : out std_logic);
  end component;

  component org2
    port(i_A          : in std_logic;
         i_B          : in std_logic;
         o_F          : out std_logic);
  end component;

  component invg
    port(i_A          : in std_logic;
         o_F          : out std_logic);
  end component;

  component xorg2
    port(i_A          : in std_logic;
         i_B          : in std_logic;
         o_F          : out std_logic);
  end component;


  -- Signal
  signal s_S         : std_logic;
  -- Signal
  signal s_Q         : std_logic;
  -- Signal
  signal s_P         : std_logic;
  -- Signal
  signal s_R         : std_logic;

begin

  ---------------------------------------------------------------------------
  -- Level 0: A xor B = s_Q // A and B = s_P
  ---------------------------------------------------------------------------

g_Xor1: xorg2
    port MAP(i_A               => i_A,
             i_B               => i_B,
             o_F               => s_Q);

g_And1: andg2
    port MAP(i_A               => i_A,
             i_B               => i_B,
             o_F               => s_P);


  ---------------------------------------------------------------------------
  -- Level 1: s_Q xor Cin = o_S // s_Q and Cin = s_R
  ---------------------------------------------------------------------------

g_Xor2: xorg2
    port MAP(i_A               => s_Q,
             i_B               => i_Cin,
             o_F               => o_S);

g_And2: andg2
    port MAP(i_A               => s_Q,
             i_B               => i_Cin,
             o_F               => s_R);


  ---------------------------------------------------------------------------
  -- Level 2: (not S and A) or (S and B)
  ---------------------------------------------------------------------------

g_Or: org2
    port MAP(i_A               => s_R,
             i_B               => s_P,
             o_F               => o_Cout);

end structure;