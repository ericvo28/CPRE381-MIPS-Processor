library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

-- AdderSubtractor: N-bit addition/subtraction unit.
-- Generic N defines bit-width (default: 32).
entity ALU is
  Generic (N: integer := 32);  -- Parameter to define the bit-width (default is 32 bits).
  
  port(
    i_Clk : in std_logic;
    i_A  : in std_logic_vector(N-1 downto 0);  -- Operand A input.
    i_B  : in std_logic_vector(N-1 downto 0);  -- Operand B input.
    instr : in std_logic_vector(N-1 downto 0);
    ALUOp  : in std_logic_vector(3 downto 0);    -- Select operation
    o_Sum : out std_logic_vector(N-1 downto 0); -- Output 
    o_zero : out std_logic; -- zero 1 if zero
    o_Ovr   : out std_logic
  );   
end ALU;

-- Architecture definition for the AdderSubtractor entity.
architecture structural of ALU is

  component NbitAddSub is
    generic (N: integer := 32);  -- Parameter to define the bit-width (default is 32 bits).
  
    port(addsub         : in std_logic;
         i_A            : in std_logic_vector(31 downto 0);
         i_B            : in std_logic_vector(31 downto 0);
         o_S            : out std_logic_vector(31 downto 0);
         o_Cout         : out std_logic;
         o_of           : out std_logic
    );   
  end component;

  component barrel_shifter is 
    port(i_clk  : in std_logic; -- Clock input
        i_I     : in std_logic_vector(31 downto 0); -- 32 bit input value
        i_S     : in std_logic_vector(4 downto 0); -- bit shift amount
        i_A     : in std_logic; -- 0 is logic, 1 is arithmetic
        i_D     : in std_logic; -- controls direction 0 is left, 1 is right
        o_O     : out std_logic_vector(31 downto 0)); -- 32 bit output
  end component;

  component and32bit is
    port(i_A          : in std_logic_vector(31 downto 0);
       i_B          : in std_logic_vector(31 downto 0);
       o_F          : out std_logic_vector(31 downto 0));
  end component;

  component xor32bit is
    port(i_A          : in std_logic_vector(31 downto 0);
       i_B          : in std_logic_vector(31 downto 0);
       o_F          : out std_logic_vector(31 downto 0));
  end component;

  component or32bit is
    port(i_A          : in std_logic_vector(31 downto 0);
       i_B          : in std_logic_vector(31 downto 0);
       o_F          : out std_logic_vector(31 downto 0));
  end component;

  component nor32bit is
    port(i_A          : in std_logic_vector(31 downto 0);
       i_B          : in std_logic_vector(31 downto 0);
       o_F          : out std_logic_vector(31 downto 0));
  end component;

  

  signal o_add : std_logic_vector(N-1 downto 0);  
  signal o_and : std_logic_vector(N-1 downto 0);  
  signal o_sub : std_logic_vector(N-1 downto 0);
  signal o_or  : std_logic_vector(N-1 downto 0);
  signal o_xor : std_logic_vector(N-1 downto 0);
  signal o_nor : std_logic_vector(N-1 downto 0);
  signal o_sll : std_logic_vector(N-1 downto 0);
  signal o_srl : std_logic_vector(N-1 downto 0);
  signal o_sra : std_logic_vector(N-1 downto 0);
  signal o_lui : std_logic_vector(N-1 downto 0);  -- Signal for LUI operation
  signal o_slt : std_logic_vector(N-1 downto 0);
  signal o_false : std_logic;

  -- Signals for overflow detection
  signal o_Ovr_add : std_logic;
  signal o_Ovr_sub : std_logic;

begin

  o_false <= '0';

  GAdd : NbitAddSub
    generic map(N => 32)
    port map(
      addsub  => '0',
      i_A     => i_A,
      i_B     => i_B,
      o_S     => o_add,
      o_Cout  => o_false,
      o_of    => o_Ovr_add
    );

  GSub : NbitAddSub
    generic map(N => 32)
    port map(
      addsub  => '1',
      i_A     => i_A,
      i_B     => i_B,
      o_S     => o_sub,
      o_Cout  => o_false,
      o_of    => o_Ovr_sub
    );

  GAnd : and32bit
    port map(
      i_A => i_A,
      i_B => i_B,
      o_F => o_and
    );

  GOr : or32bit
    port map(
      i_A => i_A,
      i_B => i_B,
      o_F => o_or
    );

  GXor : xor32bit
    port map(
      i_A => i_A,
      i_B => i_B,
      o_F => o_xor
    );

  GNor : nor32bit
    port map(
      i_A => i_A,
      i_B => i_B,
      o_F => o_nor
    );

  GSll : barrel_shifter
    port map(
      i_clk => i_Clk,
      i_I   => i_B,
      i_S   => instr(10 downto 6),
      i_A   => '0',
      i_D   => '0',
      o_O   => o_sll
    );

  GSrl : barrel_shifter
    port map(
      i_clk => i_Clk,
      i_I   => i_B,
      i_S   => instr(10 downto 6),
      i_A   => '0',
      i_D   => '1',
      o_O   => o_srl
    );

  GSra : barrel_shifter
    port map(
      i_clk => i_Clk,
      i_I   => i_B,
      i_S   => instr(10 downto 6),
      i_A   => '1',
      i_D   => '1',
      o_O   => o_sra
    );

  -- LUI operation: Shift i_B left by 16 bits
  GLui : barrel_shifter
    port map(
      i_clk => i_Clk,
      i_I   => i_B,
      i_S   => "10000",
      i_A   => '0',
      i_D   => '0',
      o_O   => o_lui
    );

  with ALUOp select
    o_Sum <=
      o_add when "0000",
      o_and when "0001",
      o_or  when "0010",
      o_xor when "0011",
      o_sll when "0100",
      o_srl when "0101",
      o_sub when "0110",
      o_nor when "0111",
      o_sra when "1000",
      o_lui when "1001",
      o_slt when "1010",
      (others => '0') when others;

  -- Assign Overflow Flag Based on ALU Operation
  process(ALUOp, o_Ovr_add, o_Ovr_sub)
  begin
    case ALUOp is
      when "0000" => -- Addition
        o_Ovr <= o_Ovr_add;
      when "0110" => -- Subtraction
        o_Ovr <= o_Ovr_sub;
      when others =>
        o_Ovr <= '0'; -- No overflow for other operations
    end case;
  end process;

  process(o_sub)
  begin
    if o_sub = x"00000000" then
      o_zero <= '1';
    else
      o_zero <= '0';
    end if;
    if to_integer(signed(i_A)) < to_integer(signed(i_B)) then
      o_slt <= x"00000001";
    else
      o_slt <= x"00000000";
    end if;
  end process;

end structural;
