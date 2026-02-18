library IEEE;
use IEEE.std_logic_1164.all;

entity tb_ALU is
  generic(gCLK_HPER   : time := 40 ns);
end tb_ALU;

architecture behavior of tb_ALU is
  
  -- Calculate the clock period as twice the half-period
  constant cCLK_PER  : time := gCLK_HPER * 2;


  component ALU
    Generic (N: integer := 32);  -- Parameter to define the bit-width (default is 32 bits).
  
    port(
      i_Clk : in std_logic;
      i_A  : in std_logic_vector(N-1 downto 0);  -- Operand A input.
      i_B  : in std_logic_vector(N-1 downto 0);  -- Operand B input.
      ALUOp  : in std_logic_vector(3 downto 0);    -- Select operation
      o_Sum : out std_logic_vector(N-1 downto 0); -- Output 
      o_zero : out std_logic -- zero 1 if zero
    );  
  end component;

  signal s_iA, s_iB, s_Sum : std_logic_vector(31 downto 0);
  signal s_ALUOp : std_logic_vector(3 downto 0);
  signal s_CLK, s_zero : std_logic;


begin

  DUT: ALU 
    port map(
      i_Clk  => s_CLK,
      i_A    => s_iA,
      i_B    => s_iB,
      ALUOp  => s_ALUOp, 
      o_Sum  => s_Sum,
      o_zero => s_zero
    );

  -- This process sets the clock value (low for gCLK_HPER, then high
  -- for gCLK_HPER). Absent a "wait" command, processes restart 
  -- at the beginning once they have reached the final statement.
  P_CLK: process
  begin
    s_CLK <= '0';
    wait for gCLK_HPER;
    s_CLK <= '1';
    wait for gCLK_HPER;
  end process;
  
  -- Testbench process  
  P_TB: process
  begin

    s_iA <= x"0000000C";
    s_iB <= x"0000002A";	-- add
    s_ALUOp <= "0000";

    wait for cCLK_PER;

    s_iA <= x"0000000C";
    s_iB <= x"0000002A";	-- and
    s_ALUOp <= "0001";

    wait for cCLK_PER;

    s_iA <= x"0000000C";
    s_iB <= x"0000002A";	-- or
    s_ALUOp <= "0010";

    wait for cCLK_PER;

    s_iA <= x"0000000C";
    s_iB <= x"0000002A";	-- xor
    s_ALUOp <= "0011";

    wait for cCLK_PER;


    s_iA <= x"0000000C";
    s_iB <= "00000000000000000000001000000000";	-- sll
    s_ALUOp <= "0100";

    wait for cCLK_PER;

    s_iA <= x"0000000C";
    s_iB <= "00000000000000000000000010000000";	-- srl
    s_ALUOp <= "0101";

    wait for cCLK_PER;

    s_iA <= x"0000000C";
    s_iB <= x"0000000C";	--sub
    s_ALUOp <= "0110";

    wait for cCLK_PER;

    s_iA <= x"0000000C";
    s_iB <= x"0000002A";	-- nor
    s_ALUOp <= "0111";

    wait for cCLK_PER;

    s_iA <= x"F000300F";
    s_iB <= "00000000000000000000011111000000";	-- sra
    s_ALUOp <= "1000";

    wait for cCLK_PER;

    s_iA <= x"00000000";
    s_iB <= x"DEADBEEF";
    s_ALUOp <= "1001";

    wait for cCLK_PER;

    wait;
  end process;
  
end behavior;
