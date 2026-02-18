-- Datapath Entity
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Datapath is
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
end Datapath;

architecture Structural of Datapath is

    -- Internal Signals
    signal ReadData1, ReadData2, ALUInputB, ALUResult : std_logic_vector(31 downto 0);

begin

    -- Register File Instance
    RegFile_inst : entity work.RegisterFile
        Port map (
            i_Clk       => clk,
            i_Rst       => reset,
            i_ReadReg1  => ReadReg1,
            i_ReadReg2  => ReadReg2,
            i_WriteReg  => WriteReg,
            i_WriteData => ALUResult,
            i_RegWrite  => RegWrite,
            o_ReadData1 => ReadData1,
            o_ReadData2 => ReadData2
        );

    -- Multiplexor Instance
    Mux_inst : entity work.Mux2to1
        Port map (
            Sel => ALUSrc,
            In0 => ReadData2,
            In1 => Immediate,
            Out_Signal => ALUInputB
        );

    -- ALU Instance
    ALU_inst : entity work.ALU
        Port map (
            A        => ReadData1,
            B        => ALUInputB,
            nAdd_Sub => nAdd_Sub,
            Result   => ALUResult
        );

end Structural;


