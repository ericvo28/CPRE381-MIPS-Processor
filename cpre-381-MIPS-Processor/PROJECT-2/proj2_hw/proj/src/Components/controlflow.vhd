library IEEE;
use IEEE.std_logic_1164.all;

entity controlunit is
    port(
        opcode      : in std_logic_vector(5 downto 0);
        func        : in std_logic_vector(5 downto 0);
        regDst      : out std_logic;
        jump        : out std_logic;
        jal         : out std_logic;
        jr          : out std_logic;
        branch      : out std_logic;
        branchnot   : out std_logic;
        memRead     : out std_logic;
        memToReg    : out std_logic;
        ALUOp       : out std_logic_vector(3 downto 0);
        ALUSrc      : out std_logic;
	    signExt	    : out std_logic;
        memWrite    : out std_logic;
        regWrite    : out std_logic;
        IRWrite     : out std_logic;
        PCWrite     : out std_logic;
	    IFFlush	    : out std_logic
    );
end controlunit;

architecture Behavior of controlunit is
    begin
        process (opcode, func)
        begin
            -- Reset all control signals to default values
            regDst      <= '0';
            jump        <= '0';
            jal         <= '0';
            jr          <= '0';
            branch      <= '0';
            branchnot   <= '0';
            memRead     <= '0';
            memToReg    <= '0';
            ALUOp       <= "0000";
            ALUSrc      <= '0';
            memWrite    <= '0';
            regWrite    <= '0';
            signExt     <= '1';
            IRWrite     <= '1';
            PCWrite     <= '1';    -- **Default to '1'**
            IFFlush     <= '0';
    
            case opcode is 
                when "000000" =>  -- R-Type instructions
                    regDst      <= '1';
                    regWrite    <= '1';
                    case func is
                        when "100000" => ALUOp <= "0000"; -- add
                        when "100001" => ALUOp <= "0000"; -- addu
                        when "100100" => ALUOp <= "0001"; -- and
                        when "100111" => ALUOp <= "0111"; -- nor
                        when "100110" => ALUOp <= "0011"; -- xor
                        when "100101" => ALUOp <= "0010"; -- or
                        when "101010" => ALUOp <= "1010"; -- slt
                        when "101011" => ALUOp <= "1010"; -- sltu
                        when "000000" => ALUOp <= "0100"; -- sll
                        when "000010" => ALUOp <= "0101"; -- srl
                        when "000011" => ALUOp <= "1000"; -- sra
                        when "100010" => ALUOp <= "0110"; -- sub
                        when "100011" => ALUOp <= "0110"; -- subu
                        when "001000" =>  -- jr
                            jr    <= '1';   
                            ALUSrc <= '1';
                            IFFlush <= '1';
                            PCWrite <= '0'; -- **Prevent PC from updating normally for jr**
                        when others => null;
                    end case;
    
                when "001000" =>  -- addi
                    ALUOp    <= "0000"; 
                    regWrite <= '1';
                    ALUSrc   <= '1';
                    signExt  <= '1';
    
                when "001001" =>  -- addiu
                    ALUOp    <= "0000"; 
                    regWrite <= '1';
                    ALUSrc   <= '1';
                    signExt  <= '1';
    
                when "001100" =>  -- andi
                    ALUOp    <= "0001"; 
                    regWrite <= '1';
                    ALUSrc   <= '1';
    
                when "001111" =>  -- lui
                    ALUOp    <= "1001"; 
                    regWrite <= '1';
                    ALUSrc   <= '1';
                    signExt  <= '1';
    
                when "100011" =>  -- lw
                    ALUOp    <= "0000"; 
                    regWrite <= '1';
                    memToReg <= '1';
                    memRead  <= '1';
                    ALUSrc   <= '1';   
                    signExt  <= '1';
    
                when "001110" =>  -- xori
                    ALUOp    <= "0011"; 
                    regWrite <= '1';
                    ALUSrc   <= '1';
                    signExt  <= '0';
    
                when "001101" =>  -- ori
                    ALUOp    <= "0010"; 
                    regWrite <= '1';
                    ALUSrc   <= '1';
                    signExt  <= '0';
    
                when "001010" =>  -- slti
                    ALUOp    <= "1010"; 
                    regWrite <= '1';
                    ALUSrc   <= '1';
                    signExt  <= '1';
    
                when "001011" =>  -- sltiu
                    ALUOp    <= "1010"; 
                    regWrite <= '1';
                    ALUSrc   <= '1';
                    signExt  <= '1';
    
                when "101011" =>  -- sw
                    ALUOp    <= "0000"; 
                    memWrite <= '1';
                    ALUSrc   <= '1'; 
                    signExt  <= '1';
    
                when "000100" =>  -- beq
                    ALUOp    <= "0110"; 
                    branch   <= '1';
                    signExt  <= '1';
		    IFFlush <= '1';
                    PCWrite <= '0';
    
                when "000101" =>  -- bne
                    ALUOp    <= "0110"; 
                    branchnot <= '1';
                    signExt  <= '1';
		    IFFlush <= '1';
                    PCWrite <= '0';
    
                when "000010" =>  -- j
                    ALUSrc   <= '1';
                    jump     <= '1';
                    IFFlush <= '1';
                    PCWrite <= '0'; 
    
                when "000011" =>  -- jal
                    jump     <= '1';
                    jal      <= '1';
                    regWrite <= '1';
                    ALUSrc   <= '1';
                    IFFlush <= '1';
                    PCWrite <= '0';
    
                when others => null;
            end case;
        end process;
    end Behavior;
    
