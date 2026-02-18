library IEEE;
use IEEE.std_logic_1164.all;

entity tb_controlflow is
  generic(gCLK_HPER   : time := 50 ns);
end tb_controlflow;

architecture behavior of tb_controlflow is
  
  -- Calculate the clock period as twice the half-period
  constant cCLK_PER  : time := gCLK_HPER / 2;


  component controlunit
    port(
            opcode      : in std_logic_vector(5 downto 0);
            func        : in std_logic_vector(5 downto 0);
            regDst      : out std_logic;
            jump        : out std_logic;
            jal         : out std_logic;
            jr          : out std_logic;
            branch      : out std_logic;
            memRead     : out std_logic;
            memToReg    : out std_logic;
            ALUOp       : out std_logic_vector(3 downto 0);
            memWrite    : out std_logic;
            regWrite    : out std_logic;
            ALUSrc      : out std_logic
    );
  end component;

  -- Temporary signals to connect to the dff component.
  signal s_opcode, s_func : std_logic_vector(5 downto 0);
  signal s_ALUOp : std_logic_vector(3 downto 0);
  signal s_CLK, s_regDst, s_jump, s_jal, s_jr, s_branch, s_memRead, s_memToReg, s_memWrite, s_regWrite, s_ALUSrc : std_logic;


begin

  DUT: controlunit 
    port map(
            opcode      => s_opcode,
            func        => s_func,
            regDst      => s_regDst,
            jump        => s_jump,
            jal         => s_jal,
            jr          => s_jr,
            branch      => s_branch,
            memRead     => s_memRead,
            memToReg    => s_memToReg,
            ALUOp       => s_ALUOp,
            memWrite    => s_memWrite,
            regWrite    => s_regWrite,
            ALUSrc      => s_ALUSrc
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

    s_opcode <= "000000";	-- addu
    s_func <= "100001";

    wait for gCLK_HPER;

    s_opcode <= "001000";       -- addi

    wait for gCLK_HPER;

    s_opcode <= "000000";       -- sub
    s_func <= "100010";

    wait for gCLK_HPER;

    s_opcode <= "000000";       -- jr
    s_func <= "001000";

    wait for gCLK_HPER;

    s_opcode <= "101011";       -- sw

    wait for gCLK_HPER;



    wait;
  end process;
  
end behavior;