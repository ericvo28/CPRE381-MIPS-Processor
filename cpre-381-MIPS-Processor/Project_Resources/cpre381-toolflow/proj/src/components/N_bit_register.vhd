library IEEE;
use IEEE.std_logic_1164.all;

entity N_bit_register is
  generic (
    N : integer := 8  -- Width of the register (default 8)
  );
  port(
    i_CLK   : in  std_logic;        -- Clock
    i_RST   : in  std_logic;        -- Reset
    i_WE    : in  std_logic;        -- Write enable
    i_D     : in  std_logic_vector(N-1 downto 0);  -- N-bit Data input
    o_Q     : out std_logic_vector(N-1 downto 0)   -- N-bit Data output
  );
end N_bit_register;

architecture structural of N_bit_register is

  component dffg
    port(
      i_CLK : in std_logic;
      i_RST : in std_logic;
      i_WE  : in std_logic;
      i_D   : in std_logic;
      o_Q   : out std_logic
    );
  end component;

begin

  gen_dff: for i in 0 to N-1 generate
    dff_inst: dffg
      port map(
        i_CLK => i_CLK,              -- Connect clock
        i_RST => i_RST,              -- Connect reset
        i_WE  => i_WE,               -- Connect write enable
        i_D   => i_D(i),             -- Connect data input
        o_Q   => o_Q(i)              -- Connect data output
      );
  end generate gen_dff;

end structural;

