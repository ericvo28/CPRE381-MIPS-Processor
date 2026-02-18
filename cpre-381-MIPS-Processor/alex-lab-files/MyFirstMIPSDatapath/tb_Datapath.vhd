-- Testbench for the Datapath
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Datapath_tb is
end Datapath_tb;

architecture Behavioral of Datapath_tb is

    -- Component Declaration
    component Datapath
        Port (
            clk        : in  std_logic;
            reset      : in  std_logic;
            nAdd_Sub   : in  std_logic;
            ALUSrc     : in  std_logic;
            RegWrite   : in  std_logic;
            ReadReg1   : in  std_logic_vector(4 downto 0);
            ReadReg2   : in  std_logic_vector(4 downto 0);
            WriteReg   : in  std_logic_vector(4 downto 0);
            Immediate  : in  std_logic_vector(31 downto 0)
        );
    end component;

    -- Signals
    signal clk, reset, nAdd_Sub, ALUSrc, RegWrite : std_logic;
    signal ReadReg1, ReadReg2, WriteReg           : std_logic_vector(4 downto 0);
    signal Immediate                              : std_logic_vector(31 downto 0);

    -- Clock Period
    constant clk_period : time := 10 ns;

begin

    -- Instantiate the Datapath
    UUT: Datapath
        Port map (
            clk        => clk,
            reset      => reset,
            nAdd_Sub   => nAdd_Sub,
            ALUSrc     => ALUSrc,
            RegWrite   => RegWrite,
            ReadReg1   => ReadReg1,
            ReadReg2   => ReadReg2,
            WriteReg   => WriteReg,
            Immediate  => Immediate
        );

    -- Clock Generation
    clk_process : process
    begin
        clk <= '0';
        wait for clk_period / 2;
        clk <= '1';
        wait for clk_period / 2;
    end process;

    -- Stimulus Process
    stim_proc: process
    begin
        -- Initialize Signals
        reset <= '1';
        nAdd_Sub <= '0';
        ALUSrc <= '0';
        RegWrite <= '0';
        ReadReg1 <= (others => '0');
        ReadReg2 <= (others => '0');
        WriteReg <= (others => '0');
        Immediate <= (others => '0');
        wait for clk_period;
        
        -- Release Reset
        reset <= '0';
        
        -- Instruction 1: addi $1, $0, 1
        wait for clk_period;
        RegWrite <= '1';
        nAdd_Sub <= '0';
        ALUSrc <= '1';
        ReadReg1 <= "00000"; -- $0
        WriteReg <= "00001"; -- $1
        Immediate <= std_logic_vector(to_signed(1, 32));
        wait for clk_period;
        
        -- Instruction 2: addi $2, $0, 2
        RegWrite <= '1';
        nAdd_Sub <= '0';
        ALUSrc <= '1';
        ReadReg1 <= "00000"; -- $0
        WriteReg <= "00010"; -- $2
        Immediate <= std_logic_vector(to_signed(2, 32));
        wait for clk_period;
        
        -- Continue for each instruction...

        -- Final Instruction: add $21, $19, $20
        RegWrite <= '1';
        nAdd_Sub <= '0';
        ALUSrc <= '0';
        ReadReg1 <= "10011"; -- $19
        ReadReg2 <= "10100"; -- $20
        WriteReg <= "10101"; -- $21
        Immediate <= (others => '0');
        wait for clk_period;
        
        -- End Simulation
        wait;
    end process;

end Behavioral;


