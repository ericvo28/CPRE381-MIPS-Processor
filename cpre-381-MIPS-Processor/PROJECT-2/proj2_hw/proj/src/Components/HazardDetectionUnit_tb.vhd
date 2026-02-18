-- HazardDetectionUnit_tb.vhd
-- Testbench for the Hazard Detection Unit (HDU)

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity HazardDetectionUnit_tb is
end HazardDetectionUnit_tb;

architecture Behavioral of HazardDetectionUnit_tb is

    -- Component Declaration for the Unit Under Test (UUT)
    component HazardDetectionUnit is
        port(
            -- Inputs
            IFIDRs       : in std_logic_vector(4 downto 0); -- Source register Rs in ID stage
            IFIDRt       : in std_logic_vector(4 downto 0); -- Source register Rt in ID stage
            IDEXRd       : in std_logic_vector(4 downto 0); -- Destination register Rd in EX stage
            IDEXRegWrite : in std_logic;                    -- RegWrite signal from EX stage
            EXMEMRd      : in std_logic_vector(4 downto 0); -- Destination register Rd in MEM stage
            EXMEMRegWrite: in std_logic;                    -- RegWrite signal from MEM stage
            -- Outputs
            PCWrite      : out std_logic;                   -- Control signal to write PC
            IFIDWrite    : out std_logic;                   -- Control signal to write IF/ID pipeline register
            Stall        : out std_logic                    -- Control signal to stall the pipeline
        );
    end component;

    -- Signal Declarations
    signal IFIDRs       : std_logic_vector(4 downto 0);
    signal IFIDRt       : std_logic_vector(4 downto 0);
    signal IDEXRd       : std_logic_vector(4 downto 0);
    signal IDEXRegWrite : std_logic;
    signal EXMEMRd      : std_logic_vector(4 downto 0);
    signal EXMEMRegWrite: std_logic;

    signal PCWrite      : std_logic;
    signal IFIDWrite    : std_logic;
    signal Stall        : std_logic;

begin

    -- Instantiate the Unit Under Test (UUT)
    uut: HazardDetectionUnit
        port map(
            IFIDRs       => IFIDRs,
            IFIDRt       => IFIDRt,
            IDEXRd       => IDEXRd,
            IDEXRegWrite => IDEXRegWrite,
            EXMEMRd      => EXMEMRd,
            EXMEMRegWrite=> EXMEMRegWrite,
            PCWrite      => PCWrite,
            IFIDWrite    => IFIDWrite,
            Stall        => Stall
        );

    -- Stimulus Process
    stimulus: process
    begin
        -- Initialize inputs
        IFIDRs        <= (others => '0');
        IFIDRt        <= (others => '0');
        IDEXRd        <= (others => '0');
        IDEXRegWrite  <= '0';
        EXMEMRd       <= (others => '0');
        EXMEMRegWrite <= '0';
        wait for 10 ns;

        -- Test Case 1: No Hazard
        -- IDEXRegWrite = '0'; EXMEMRegWrite = '0'
        -- Expected Outputs: PCWrite = '1', IFIDWrite = '1', Stall = '0'
        report "Test Case 1: No Hazard";
        IDEXRegWrite  <= '0';
        EXMEMRegWrite <= '0';
        IDEXRd        <= "00001"; -- any value
        EXMEMRd       <= "00010"; -- any value
        IFIDRs        <= "00011";
        IFIDRt        <= "00100";
        wait for 10 ns;
        assert (PCWrite = '1' and IFIDWrite = '1' and Stall = '0')
            report "Test Case 1 Failed: No Hazard but control signals incorrect" severity error;

        -- Test Case 2: Hazard between ID/EX and IF/ID (IDEXRd = IFIDRs)
        -- IDEXRegWrite = '1'; IDEXRd matches IFIDRs
        -- Expected Outputs: PCWrite = '0', IFIDWrite = '0', Stall = '1'
        report "Test Case 2: Hazard between ID/EX and IF/ID (IDEXRd = IFIDRs)";
        IDEXRegWrite  <= '1';
        IDEXRd        <= "00011"; -- Matches IFIDRs
        EXMEMRegWrite <= '0';
        wait for 10 ns;
        assert (PCWrite = '0' and IFIDWrite = '0' and Stall = '1')
            report "Test Case 2 Failed: Hazard not detected correctly" severity error;

        -- Test Case 3: Hazard between ID/EX and IF/ID (IDEXRd = IFIDRt)
        -- IDEXRegWrite = '1'; IDEXRd matches IFIDRt
        -- Expected Outputs: PCWrite = '0', IFIDWrite = '0', Stall = '1'
        report "Test Case 3: Hazard between ID/EX and IF/ID (IDEXRd = IFIDRt)";
        IDEXRegWrite  <= '1';
        IDEXRd        <= "00100"; -- Matches IFIDRt
        wait for 10 ns;
        assert (PCWrite = '0' and IFIDWrite = '0' and Stall = '1')
            report "Test Case 3 Failed: Hazard not detected correctly" severity error;

        -- Test Case 4: Hazard between EX/MEM and IF/ID (EXMEMRd = IFIDRs)
        -- EXMEMRegWrite = '1'; EXMEMRd matches IFIDRs
        -- Expected Outputs: PCWrite = '0', IFIDWrite = '0', Stall = '1'
        report "Test Case 4: Hazard between EX/MEM and IF/ID (EXMEMRd = IFIDRs)";
        IDEXRegWrite  <= '0';
        EXMEMRegWrite <= '1';
        EXMEMRd       <= "00011"; -- Matches IFIDRs
        wait for 10 ns;
        assert (PCWrite = '0' and IFIDWrite = '0' and Stall = '1')
            report "Test Case 4 Failed: Hazard not detected correctly" severity error;

        -- Test Case 5: No Hazard when RegWrite is '0'
        -- IDEXRegWrite = '0'; even if IDEXRd matches IFIDRs
        -- Expected Outputs: PCWrite = '1', IFIDWrite = '1', Stall = '0'
        report "Test Case 5: No Hazard when RegWrite is '0'";
        IDEXRegWrite  <= '0';
        IDEXRd        <= "00011"; -- Matches IFIDRs
        EXMEMRegWrite <= '0';
        wait for 10 ns;
        assert (PCWrite = '1' and IFIDWrite = '1' and Stall = '0')
            report "Test Case 5 Failed: Incorrectly detected hazard when RegWrite is '0'" severity error;

        -- Test Case 6: Hazard with both IDEX and EXMEM
        -- IDEXRegWrite = '1'; IDEXRd matches IFIDRt
        -- EXMEMRegWrite = '1'; EXMEMRd matches IFIDRs
        -- Expected Outputs: PCWrite = '0', IFIDWrite = '0', Stall = '1'
        report "Test Case 6: Hazard with both IDEX and EXMEM";
        IDEXRegWrite  <= '1';
        IDEXRd        <= "00100"; -- Matches IFIDRt
        EXMEMRegWrite <= '1';
        EXMEMRd       <= "00011"; -- Matches IFIDRs
        wait for 10 ns;
        assert (PCWrite = '0' and IFIDWrite = '0' and Stall = '1')
            report "Test Case 6 Failed: Hazard not detected correctly" severity error;

        -- Test Case 7: No Hazard with different registers
        report "Test Case 7: No Hazard with different registers";
        IDEXRegWrite  <= '1';
        IDEXRd        <= "00101"; -- Does not match IFIDRs or IFIDRt
        EXMEMRegWrite <= '1';
        EXMEMRd       <= "00110"; -- Does not match IFIDRs or IFIDRt
        wait for 10 ns;
        assert (PCWrite = '1' and IFIDWrite = '1' and Stall = '0')
            report "Test Case 7 Failed: Incorrectly detected hazard" severity error;

        -- End of simulation
        report "Testbench completed successfully";
        wait;
    end process stimulus;

end Behavioral;
