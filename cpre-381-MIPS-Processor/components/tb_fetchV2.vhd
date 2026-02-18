library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_fetchV2 is
-- Testbench has no ports
end tb_fetchV2;

architecture behavior of tb_fetchV2 is

    -- Component Declaration for the Unit Under Test (UUT)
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

    -- Signals for driving the inputs
    signal iCLK      : std_logic := '0';
    signal iRST      : std_logic := '0';
    signal zero      : std_logic := '0';
    signal jump      : std_logic := '0';
    signal branch    : std_logic := '0';
    signal instr     : std_logic_vector(31 downto 0) := (others => '0');
    
    -- Signal for capturing the output
    signal o_pc      : std_logic_vector(31 downto 0);

    -- Clock period definition
    constant CLK_PERIOD : time := 10 ns;

begin

    -- Instantiate the Unit Under Test (UUT)
    uut: fetchV2
        port map (
            iCLK => iCLK,
            iRST => iRST,
            zero => zero,
            jump => jump,
            branch => branch,
            instr => instr,
            o_pc => o_pc
        );

    -- Clock process definitions
    clk_process : process
    begin
        iCLK <= '0';
        wait for CLK_PERIOD/2;
        iCLK <= '1';
        wait for CLK_PERIOD/2;
    end process;

    -- Stimulus process
    stim_proc: process
    begin
        -- Initialize Inputs
        iRST <= '1';    -- Reset active
        wait for 20 ns;
        
        iRST <= '0';    -- Deassert Reset
        instr <= x"00000001"; -- Set instruction
        wait for 20 ns;
        
        -- Test case 1: No jump, no branch
        zero <= '0';
        jump <= '0';
        branch <= '0';
        instr <= x"00000004";
        wait for 40 ns;
        
        -- Test case 2: Branch taken
        branch <= '1';
        zero <= '1';  -- Simulating condition for branch taken
        wait for 40 ns;

        -- Test case 3: Jump
        jump <= '1';
        instr <= x"01000000";
        wait for 40 ns;
        
        -- Test case 4: Reset triggered again
        iRST <= '1';
        wait for 20 ns;
        
        -- End of simulation
        wait;
    end process;

end behavior;
