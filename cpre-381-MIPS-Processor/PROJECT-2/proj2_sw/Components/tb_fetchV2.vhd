library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_fetchV2 is
  generic(gCLK_HPER   : time := 40 ns);
end tb_fetchV2;

architecture behavior of tb_fetchV2 is

  constant cCLK_PER  : time := gCLK_HPER * 2;

    component fetchV2 is
        port(
            iCLK        : in std_logic;
            iRST        : in std_logic;
            zero        : in std_logic;
            jump        : in std_logic;
            branch      : in std_logic;
            instr       : in std_logic_vector(31 downto 0);
            o_pc        : out std_logic_vector(31 downto 0)
        );
    end component;


    signal s_iRST      : std_logic;
    signal s_zero      : std_logic;
    signal s_jump      : std_logic;
    signal s_branch    : std_logic;
    signal s_instr     : std_logic_vector(31 downto 0) := (others => '0');
    signal s_pc        : std_logic_vector(31 downto 0);
    signal s_CLK       : std_logic;



begin

    DUT: fetchV2
        port map (
            iCLK => s_CLK,
            iRST => s_iRST,
            zero => s_zero,
            jump => s_jump,
            branch => s_branch,
            instr => s_instr,
            o_pc => s_pc
        );


  P_CLK: process
  begin
    s_CLK <= '0';
    wait for gCLK_HPER;
    s_CLK <= '1';
    wait for gCLK_HPER;
  end process;

    P_TB: process
    begin

        s_iRST <= '1';   
        wait for cCLK_PER;
        
        s_iRST <= '0';  
        s_instr <= x"00000001";
        wait for cCLK_PER;
        
      
        s_zero <= '0';
        s_jump <= '0';		-- default
        s_branch <= '0';
        s_instr <= x"00000004";
        wait for cCLK_PER;
  
        s_jump <= '1';
        s_instr <= x"01000000";	-- jump
        wait for cCLK_PER;
     
	s_jump <= '0';
        s_branch <= '1';
        s_zero <= '1';  -- branch
        wait for cCLK_PER;
        
        s_iRST <= '1';
        wait for cCLK_PER;	-- reset
        
        wait;
    end process;

end behavior;
