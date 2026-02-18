library IEEE;
use IEEE.std_logic_1164.all;

-- Entity declaration for the 2:1 multiplexer
entity mux2to1 is
  port(
    I0      : in  std_logic;  -- First input
    I1      : in  std_logic;  -- Second input
    S       : in  std_logic;  -- Select line
    MUX_OUT : out std_logic   -- Output of the multiplexer
  );
end mux2to1;

-- Architecture using structural VHDL to connect components
architecture structural of mux2to1 is

  -- Component declarations for invg, andg2, and org2
  component invg
    port(
      i_A : in  std_logic;
      o_F : out std_logic
    );
  end component;

  component andg2
    port(
      i_A : in  std_logic;
      i_B : in  std_logic;
      o_F : out std_logic
    );
  end component;

  component org2
    port(
      i_A : in  std_logic;
      i_B : in  std_logic;
      o_F : out std_logic
    );
  end component;

  -- Signals for internal connections
  signal S_NOT   : std_logic;
  signal AND1_OUT : std_logic;
  signal AND2_OUT : std_logic;

begin

  -- Instantiate the NOT gate for the select line
  NOT_S: invg
    port map(
      i_A => S,
      o_F => S_NOT
    );

  -- Instantiate the first AND gate for I0 and NOT S
  AND1: andg2
    port map(
      i_A => I0,
      i_B => S_NOT,
      o_F => AND1_OUT
    );

  -- Instantiate the second AND gate for I1 and S
  AND2: andg2
    port map(
      i_A => I1,
      i_B => S,
      o_F => AND2_OUT
    );

  -- Instantiate the OR gate to get the final output
  OR1: org2
    port map(
      i_A => AND1_OUT,
      i_B => AND2_OUT,
      o_F => MUX_OUT
    );

end structural;

