-------------------------------------------------------------------------
-- Christian Alicea
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;  -- For arithmetic operations if needed

entity NbitAddSub is
  generic(N : integer := 32);  -- Data width, default is 32 bits
  port(
    addsub : in std_logic;                          -- '0' for add, '1' for subtract
    i_A    : in std_logic_vector(N-1 downto 0);     -- Input operand A
    i_B    : in std_logic_vector(N-1 downto 0);     -- Input operand B
    o_S    : out std_logic_vector(N-1 downto 0);    -- Sum/Difference output
    o_Cout : out std_logic;                          -- Carry out
    o_of   : out std_logic
  );
end NbitAddSub;

architecture mixed of NbitAddSub is

  -- Full Adder Component Declaration
  component fullAdder is
    port(
      i_A    : in std_logic;
      i_B    : in std_logic;
      i_Cin  : in std_logic;
      o_S    : out std_logic;
      o_Cout : out std_logic
    );
  end component;

  -- N-bit 2-to-1 Multiplexer Component Declaration with Generic
  component mux2t1_N is
    generic(N : integer := 32);
    port(
      i_S  : in std_logic;                          -- Select signal
      i_D0 : in std_logic_vector(N-1 downto 0);     -- Input 0
      i_D1 : in std_logic_vector(N-1 downto 0);     -- Input 1
      o_O  : out std_logic_vector(N-1 downto 0)     -- Output
    );
  end component;

  -- Signals for internal connections
  signal c_C : std_logic_vector(N downto 0);        -- Carry signals
  signal s_B : std_logic_vector(N-1 downto 0);      -- Inverted B when subtracting
  signal s_D : std_logic_vector(N-1 downto 0);      -- MUX output to Adder B input
  signal msbs : std_logic_vector(3 downto 0);
  signal output : std_logic_vector(N-1 downto 0);

begin

  -- Initialize carry-in based on operation (0 for add, 1 for subtract)
  c_C(0) <= addsub;
  -- o_of   <= '0';

  -- Invert i_B when subtracting
  s_B <= not i_B;

  -- Multiplexer selects between i_B and s_B based on addsub
  mux1: mux2t1_N
    generic map(N => N)
    port map(
      i_S  => addsub,
      i_D0 => i_B,      -- Use i_B for addition
      i_D1 => s_B,      -- Use inverted i_B for subtraction
      o_O  => s_D       -- Output to Adder B input
    );

  -- Generate N full adders for N-bit addition/subtraction
  G_NBit_ADDER: for i in 0 to N-1 generate
    AdderI: fullAdder
      port map(
        i_A    => i_A(i),
        i_B    => s_D(i),
        i_Cin  => c_C(i),
        o_S    => output(i),
        o_Cout => c_C(i + 1)
      );
    o_S(i) <= output(i);
  end generate G_NBit_ADDER;

  o_Cout <= c_C(N);

  -- Corrected Overflow Detection Logic
  process (i_A, i_B, output, addsub)
  begin 
    if addsub = '0' then -- Addition
      o_of <= (i_A(N-1) and i_B(N-1) and not output(N-1)) or
              (not i_A(N-1) and not i_B(N-1) and output(N-1));
    else -- Subtraction
      o_of <= (i_A(N-1) and not i_B(N-1) and not output(N-1)) or
              (not i_A(N-1) and i_B(N-1) and output(N-1));
    end if;
  end process;

end mixed;
