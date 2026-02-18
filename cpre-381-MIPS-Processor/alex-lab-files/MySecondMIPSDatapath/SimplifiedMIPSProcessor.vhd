library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity SimplifiedMIPSProcessor is
    Port (
        clk        : in  std_logic;
        reset      : in  std_logic;
        nAdd_Sub   : in  std_logic; -- '0' for add, '1' for subtract
        ALUSrc     : in  std_logic; -- '0' for ReadData2, '1' for Immediate
        RegWrite   : in  std_logic; -- Write enable for register file
        MemWrite   : in  std_logic; -- Write enable for data memory
        ReadReg1   : in  std_logic_vector(4 downto 0);
        ReadReg2   : in  std_logic_vector(4 downto 0);
        WriteReg   : in  std_logic_vector(4 downto 0);
        Immediate  : in  std_logic_vector(15 downto 0);
        ext_type   : in  std_logic; -- '1' for sign extension, '0' for zero extension
        MemToReg   : in  std_logic; -- '0' for ALUResult, '1' for MemData
        ALUResult_out : out std_logic_vector(31 downto 0)
    );
end SimplifiedMIPSProcessor;

architecture Structural of SimplifiedMIPSProcessor is

    -- Internal Signals
    signal ReadData1, ReadData2 : std_logic_vector(31 downto 0);
    signal Extended_Immediate : std_logic_vector(31 downto 0);
    signal ALUInputB, ALUResult : std_logic_vector(31 downto 0);
    signal MemData : std_logic_vector(31 downto 0);
    signal WriteData : std_logic_vector(31 downto 0);

begin

    -- Register File Instance
    RegFile_inst : entity work.RegisterFile
        Port map (
            i_Clk       => clk,
            i_Rst       => reset,
            i_ReadReg1  => ReadReg1,
            i_ReadReg2  => ReadReg2,
            i_WriteReg  => WriteReg,
            i_WriteData => WriteData,
            i_RegWrite  => RegWrite,
            o_ReadData1 => ReadData1,
            o_ReadData2 => ReadData2
        );

    -- Extender Instance
    Extender_inst : entity work.Extender
        Port map (
            immediate_in => Immediate,
            ext_type     => ext_type,
            extended_out => Extended_Immediate
        );

    -- Multiplexor for ALU Input B
    ALUSrcMux_inst : entity work.Mux2to1
        Port map (
            Sel        => ALUSrc,
            In0        => ReadData2,
            In1        => Extended_Immediate,
            Out_Signal => ALUInputB
        );

    -- ALU Instance
    ALU_inst : entity work.ALU
        Port map (
            A         => ReadData1,
            B         => ALUInputB,
            nAdd_Sub  => nAdd_Sub,
            Result    => ALUResult
        );

    -- Data Memory Instance
    DataMem_inst : entity work.mem
        generic map (
            DATA_WIDTH => 32,
            ADDR_WIDTH => 10
        )
        Port map (
            clk  => clk,
            addr => ALUResult(9 downto 0), -- Assuming 10-bit addresses
            data => ReadData2, -- Data to write
            we   => MemWrite,  -- Write enable
            q    => MemData    -- Data read
        );

    -- Multiplexor for Write Data to Register File (MemToReg)
    MemToRegMux_inst : entity work.Mux2to1
        Port map (
            Sel        => MemToReg,
            In0        => ALUResult,
            In1        => MemData,
            Out_Signal => WriteData
        );

    -- Output the ALUResult for observation
    ALUResult_out <= ALUResult;

end Structural;


