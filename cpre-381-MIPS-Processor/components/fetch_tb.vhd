library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_fetchV2 is
end tb_fetchV2;

architecture behavior of tb_fetchV2 is

    -- Component declaration of fetchV2
    component fetchV2
        port(
            iCLK        : in std_logic;
            iRST        : in std_logic;
            zero        : in std_logic;
            jump        : in std_logic;
            branch      : in std_logic;
            startAddr   : in std_logic_vector(31 downto 0);
            instr       : out std_logic_vector(31 downto 0)
        );
    end component;

    -- Signals for testbench
    signal tb_CLK        : std_logic := '0';
    signal tb_RST        : std_logic := '0';
    signal tb_zero       : std_logic := '0';
    signal tb_jump       : std_logic := '0';
    signal tb_branch     : std_logic := '0';
    signal tb_startAddr  : std_logic_vector(31 downto 0) := (others => '0');
    signal tb_instr      : std_logic_vector(31 downto 0);

    -- Clock period definition
    constant CLK_PERIOD : time := 10 ns;

begin

    -- Instantiate the Unit Under Test (UUT)
    UUT: fetchV2
        port map(
            iCLK => tb_CLK,
            iRST => tb_RST,
            zero => tb_zero,
            jump => tb_jump,
            branch => tb_branch,
            startAddr => tb_startAddr,
            instr => tb_instr
        );

    -- Clock generation process
    clk_process : process
    begin
        while true loop
            tb_CLK <= '0';
            wait for CLK_PERIOD / 2;
            tb_CLK <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
    end process;

    -- Test procedure
    stimulus : process
    begin
        -- Reset the system
        tb_RST <= '1';
        wait for CLK_PERIOD;
        tb_RST <= '0';

        -- Provide an initial start address
        tb_startAddr <= x"00000004";
        wait for CLK_PERIOD;

        -- Test normal fetch operation (no branch or jump)
        tb_zero <= '0';
        tb_branch <= '0';
        tb_jump <= '0';
        wait for CLK_PERIOD;

        -- Test branch taken condition
        tb_zero <= '1';  -- Assume zero flag is set (branch should be taken)
        tb_branch <= '1';
        wait for CLK_PERIOD;

        -- Test jump condition
        tb_jump <= '1';
        wait for CLK_PERIOD;

        -- Test reset condition
        tb_RST <= '1';
        wait for CLK_PERIOD;
        tb_RST <= '0';
        wait for CLK_PERIOD;

        -- End simulation
        wait;
    end process;

end behavior;

