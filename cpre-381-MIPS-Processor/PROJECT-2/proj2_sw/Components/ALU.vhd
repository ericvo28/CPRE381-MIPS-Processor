
library IEEE;
use IEEE.std_logic_1164.all;

-- AdderSubtractor: N-bit addition/subtraction unit.
-- Generic N defines bit-width (default: 32).
entity ALU is
  Generic (N: integer := 32);  -- Parameter to define the bit-width (default is 32 bits).
  
  port(
    i_Clk : in std_logic;
    i_A  : in std_logic_vector(N-1 downto 0);  -- Operand A input.
    i_B  : in std_logic_vector(N-1 downto 0);  -- Operand B input.
    ALUOp  : in std_logic_vector(3 downto 0);    -- Select operation
    o_Sum : out std_logic_vector(N-1 downto 0); -- Output 
    o_zero : out std_logic -- zero 1 if zero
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
         o_Cout         : out std_logic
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
  signal o_nor  : std_logic_vector(N-1 downto 0);
  signal o_sll  : std_logic_vector(N-1 downto 0);
  signal o_srl  : std_logic_vector(N-1 downto 0);
  signal o_sra  : std_logic_vector(N-1 downto 0);
  signal o_false  : std_logic;

begin

  o_false <= '0';

  GAdd : NbitAddSub
	generic map(N => 32)
	port map(
	  addsub  => '0',
          i_A     => i_A,
          i_B     => i_B,
          o_S     => o_add,
          o_Cout  => o_false
        );

  GSub : NbitAddSub
	generic map(N => 32)
	port map(
	  addsub  => '1',
          i_A     => i_A,
          i_B     => i_B,
          o_S     => o_sub,
          o_Cout  => o_false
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
         i_I => i_A,
         i_S => i_B(10 downto 6),
         i_A => '0',
         i_D => '0',
         o_O => o_sll
       );

  GSrl : barrel_shifter
       port map(
	 i_clk => i_Clk,
         i_I => i_A,
         i_S => i_B(10 downto 6),
         i_A => '0',
         i_D => '1',
         o_O => o_srl
       );

  GSra : barrel_shifter
       port map(
	 i_clk => i_Clk,
         i_I => i_A,
         i_S => i_B(10 downto 6),
         i_A => '1',
         i_D => '1',
         o_O => o_sra
       );



with ALUOp select o_Sum <=
	o_add when "0000",
	o_and when "0001",
	o_or when "0010",
	o_xor when "0011",
	o_sll when "0100",
	o_srl when "0101",
	o_sub when "0110",
	o_nor when "0111",
	o_sra when "1000",
	(others => '0') when others;

process(o_sub)
begin
	if o_sub = x"00000000" then
		o_zero <= '1';
	else
		o_zero <= '0';
	end if;

end process;
 

end structural;
