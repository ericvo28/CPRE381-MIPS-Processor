-------------------------------------------------------------------------
-- Joseph Zambreno
-- Department of Electrical and Computer Engineering
-- Iowa State University
-------------------------------------------------------------------------


-- tb_N_bit_register.vhd
-------------------------------------------------------------------------
-- DESCRIPTION: This file contains a simple VHDL testbench for the
-- N-bit register with parallel access and reset.
--
--
-- NOTES:
-- 8/19/16 by JAZ::Design created.
-- 11/25/19 by H3:Changed name to avoid name conflict with Quartus
--          primitives.
-------------------------------------------------------------------------

library IEEE;
use IEEE.std_logic_1164.all;

entity tb_N_bit_register is
  generic(gCLK_HPER   : time := 50 ns;  -- Clock half-period
           N : integer := 8             -- Default width of the register
           );
end tb_N_bit_register;

architecture behavior of tb_N_bit_register is
  
  -- Calculate the clock period as twice the half-period
  constant cCLK_PER  : time := gCLK_HPER * 2;

  -- Component declaration for N-bit register
  component N_bit_register
    generic(
      N : integer := 8
    );
    port(
      i_CLK : in  std_logic;
      i_RST : in  std_logic;
      i_WE  : in  std_logic;
      i_D   : in  std_logic_vector(N-1 downto 0);
      o_Q   : out std_logic_vector(N-1 downto 0)
    );
  end component;

  -- Temporary signals to connect to the N-bit register component
  signal s_CLK, s_RST, s_WE  : std_logic;
  signal s_D, s_Q : std_logic_vector(N-1 downto 0);

begin

  -- Instantiate the N-bit register
  DUT: N_bit_register
  generic map(N => N)  -- Set the width of the register
  port map(
    i_CLK => s_CLK, 
    i_RST => s_RST,
    i_WE  => s_WE,
    i_D   => s_D,
    o_Q   => s_Q
  );

  -- Clock generation process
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
    -- Initialize and reset the register
    s_RST <= '1';
    s_WE  <= '0';
    s_D   <= (others => '0');  -- Set all bits of input to 0
    wait for cCLK_PER;

    -- Write value "10101010" to the register (for an 8-bit register)
    s_RST <= '0';
    s_WE  <= '1';
    s_D   <= "10101010";  -- Modify the pattern based on your test case
    wait for cCLK_PER;  

    -- Hold the value (disable write)
    s_WE  <= '0';
    s_D   <= (others => '0');  -- Don't care, write is disabled
    wait for cCLK_PER;  

    -- Write a new value "11001100" to the register
    s_WE  <= '1';
    s_D   <= "11001100";  
    wait for cCLK_PER;  

    -- Hold the new value (disable write)
    s_WE  <= '0';
    s_D   <= (others => '1');  -- Don't care, write is disabled
    wait for cCLK_PER;  

    -- Add more test cases as needed...

    wait;
  end process;
  
end behavior;

