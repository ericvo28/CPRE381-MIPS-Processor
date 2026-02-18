library IEEE;
use IEEE.std_logic_1164.all;

-- AdderSubtractor: N-bit addition/subtraction unit.
-- Generic N defines bit-width (default: 32).
entity AdderSubtractor is
  Generic (N: integer := 32);  -- Parameter to define the bit-width (default is 32 bits).
  
  port(
    i_A  : in std_logic_vector(N-1 downto 0);  -- Operand A input.
    i_B  : in std_logic_vector(N-1 downto 0);  -- Operand B input.
    i_C  : in std_logic;                        -- Carry-in (used for addition).
    i_S  : in std_logic;                        -- Select signal to choose between add or subtract.
    o_Sum : out std_logic_vector(N-1 downto 0); -- Output for the computed sum or difference.
    o_O   : out std_logic                      -- Output for the carry-out or borrow-out.
  );   
end AdderSubtractor;

-- Architecture definition for the AdderSubtractor entity.
architecture structural of AdderSubtractor is

  -- Component declaration for N-bit Ripple Carry Adder.
  component NBitRippleCarryAdder is
    generic(N: integer := 32);  -- Parameter to define bit-width (default is 32 bits).
    port(
      i_A2 : in std_logic_vector(N-1 downto 0);  -- Input A for the adder.
      i_B2 : in std_logic_vector(N-1 downto 0);  -- Input B for the adder.
      i_C2 : in std_logic;                        -- Carry-in input for the adder.
      o_Output2 : out std_logic_vector(N-1 downto 0); -- Sum output of the adder.
      o_Cout2 : out std_logic                    -- Carry-out output of the adder.
    );
  end component;
  
  -- Component declaration for One's Complement (used to perform two's complement for subtraction).
  component OnesComp is
    generic(N : integer := 8);  -- Parameter to define bit-width (default is 8 bits).
    port(
      i_D0  : in std_logic_vector(N-1 downto 0); -- Input operand for one's complement.
      o_O   : out std_logic_vector(N-1 downto 0) -- Output for the one's complement result.
    );
  end component;

  -- Component declaration for 2-to-1 multiplexer (used to select between B and its complement).
  component mux2t1_N is
    generic(N : integer := 8);  -- Parameter to define bit-width (default is 8 bits).
    port(
      i_D0 : in std_logic_vector(N-1 downto 0); -- Input 0 (usually operand B).
      i_D1 : in std_logic_vector(N-1 downto 0); -- Input 1 (complement of operand B).
      i_S  : in std_logic;                      -- Select signal (to choose between i_D0 and i_D1).
      o_O  : out std_logic_vector(N-1 downto 0) -- Output of the multiplexer.
    );
  end component;

  -- Internal signal to hold the one's complement result of B.
  signal o_Comp : std_logic_vector(N-1 downto 0);  
  -- Internal signal to hold the selected input (either B or its complement).
  signal o_Sel  : std_logic_vector(N-1 downto 0);

begin

  -- Instantiate the OnesComp component to calculate the one's complement of B.
  GOnesComp : OnesComp
    generic map(N)
    port map(
      i_D0 => i_B,     -- Connect B as the input.
      o_O  => o_Comp   -- Connect output to o_Comp (one's complement of B).
    ); 

  -- Instantiate the mux2t1_N component to select between B and its one's complement.
  Gmux2t1_N : mux2t1_N
    generic map(N)
    port map(
      i_D0 => i_B,     -- Connect B as input 0 (for addition).
      i_D1 => o_Comp,  -- Connect one's complement of B as input 1 (for subtraction).
      i_S  => i_S,     -- Select signal (choose addition or subtraction).
      o_O  => o_Sel    -- Output the selected input (either B or its complement).
    );

  -- Instantiate the NBitRippleCarryAdder to perform the addition or subtraction.
  GNBitRippleCarryAdder : NBitRippleCarryAdder
    generic map(N)
    port map(
      i_A2 => i_A,     -- Connect A as the first operand.
      i_B2 => o_Sel,   -- Connect the selected input (B or complement) as the second operand.
      i_C2 => i_S,     -- Carry-in signal (0 for addition, 1 for subtraction).
      o_Output2 => o_Sum,  -- Output the result (sum or difference).
      o_Cout2   => o_O     -- Output the carry-out (or borrow-out in case of subtraction).
    );

end structural;

