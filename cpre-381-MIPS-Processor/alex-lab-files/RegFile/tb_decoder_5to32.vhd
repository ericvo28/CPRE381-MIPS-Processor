library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Testbench entity
entity tb_decoder_5to32 is
end tb_decoder_5to32;

-- Testbench architecture
architecture behavior of tb_decoder_5to32 is

  -- Signals to drive inputs and capture outputs
  signal D_IN  : std_logic_vector(4 downto 0);   -- 5-bit input
  signal F_OUT : std_logic_vector(31 downto 0);  -- 32-bit output

  -- Instantiate the 5-to-32 decoder
  component decoder_5to32
    Port (
      D_IN  : in  std_logic_vector(4 downto 0);
      F_OUT : out std_logic_vector(31 downto 0)
    );
  end component;

begin

  -- Instantiate decoder under test (DUT)
  DUT: decoder_5to32
    port map(
      D_IN  => D_IN,
      F_OUT => F_OUT
    );

  -- Stimulus process to drive the test signals
  stim_proc: process
  begin
    -- Test with input "00000" (expecting output "00000001")
    D_IN <= "00000";
    wait for 100 ns;

    -- Test with input "00001" (expecting output "00000010")
    D_IN <= "00001";
    wait for 100 ns;

    -- Test with input "00100" (expecting output "00010000")
    D_IN <= "00100";
    wait for 100 ns;

    -- Test with input "10111" (expecting output "00000000100000000000000000000000")
    D_IN <= "10111";
    wait for 100 ns;

    -- Test with input "11111" (expecting output "10000000000000000000000000000000")
    D_IN <= "11111";
    wait for 100 ns;

    -- Stop simulation
    wait;
  end process;

end behavior;
