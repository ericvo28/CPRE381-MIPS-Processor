library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity ForwardingUnit is
    port(
        i_IFIDInstr     : in std_logic_vector(31 downto 0);
        i_IDEXInstr     : in std_logic_vector(31 downto 0);
        i_EXMEMInstr    : in std_logic_vector(31 downto 0);
        i_MEMWBInstr    : in std_logic_vector(31 downto 0);
	i_CTRLWB1	: in std_logic_vector(3 downto 0); --IDEX
	i_CTRLWB2	: in std_logic_vector(3 downto 0); -- EX/MEM WriteBack control signal 
	i_CTRLWB3	: in std_logic_vector(3 downto 0); -- MEM/WB WriteBack control signal
	o_ForwardMuxA	: out std_logic_vector(1 downto 0);
	o_ForwardMuxB	: out std_logic_vector(1 downto 0);
	o_ForwardBranchRs : out std_logic_vector(1 downto 0);
	o_ForwardBranchRt : out std_logic_vector(1 downto 0)
    );
end ForwardingUnit;



architecture mixed of ForwardingUnit is
	signal s_EXMEMRegWrite	: std_logic;
	signal s_MEMWBRegWrite	: std_logic;
	signal s_IFIDrs		: std_logic_vector(4 downto 0);
       	signal s_IFIDrt		: std_logic_vector(4 downto 0);
	signal s_IDEXrs		: std_logic_vector(4 downto 0);
       	signal s_IDEXrt		: std_logic_vector(4 downto 0);
	signal s_EXMEMrd	: std_logic_vector(4 downto 0);
	signal s_MEMWBrd	: std_logic_vector(4 downto 0);
	signal s_sw 		: std_logic;
	signal s_MEMWBImm	: std_logic;
        signal s_EXMEMImm	: std_logic;
	signal s_IDEXImm	: std_logic;
	signal s_IDEXisMEMInstr : std_logic;
	signal s_IDEXrd 	: std_logic_vector(4 downto 0);
	signal s_IDEXRegWrite 	: std_logic;
	


begin

		 	s_sw <= '1' when (i_IDEXInstr(31 downto 26) = "101011") or (i_EXMEMInstr(31 downto 26) = "101011")
				else '0';

			s_IFIDrs <= i_IFIDInstr(25 downto 21);
			s_IFIDrt <= i_IFIDInstr(20 downto 16);
			s_IDEXrs <= i_IDEXInstr(25 downto 21);
                        s_IDEXrt <= i_IDEXInstr(20 downto 16);
			s_IDEXrd <= i_IDEXInstr(15 downto 11) when (i_IDEXInstr(31 downto 26) =  "000000") 
				else i_IDEXInstr(20 downto 16);
			
			s_EXMEMrd <= i_EXMEMInstr(15 downto 11) when (i_EXMEMInstr(31 downto 26) =  "000000") 
				else i_EXMEMInstr(20 downto 16);

			s_MEMWBrd <= i_MEMWBInstr(15 downto 11) when (i_MEMWBInstr(31 downto 26) = "000000") 
				else i_MEMWBInstr(20 downto 16);

			s_IDEXRegWrite <= (i_CTRLWB1(3) or s_sw);
			s_EXMEMRegWrite <= (i_CTRLWB2(3) or s_sw);
                        s_MEMWBRegWrite <= (i_CTRLWB3(3) or s_sw);
			
			--Handles case that causes issues when there is a inst that is an immediate--

			s_IDEXImm <= '0' when i_IDEXInstr(31 downto 26) = "000000" or i_IDEXInstr(31 downto 26) = "000100" or i_IDEXInstr(31 downto 26) = "000101" --This excuses branches from then not forwarding 
				else '1';																--Since they are the only immediate instruction that
				--s_MEMWBImm <= '0' when i_MEMWBInstr(31 downto 26) = "000000"										--Doesn't take in an actual immediate value
				--else '1';
				--s_EXMEMImm <= '0' when i_EXMEMInstr(31 downto 26) = "000000"
				--else '1';
			--s_IDEXisMEMInstr <= '1' when i_IDEXInstr(31 downto 26) = "101011" or i_IDEXInstr(31 downto 26) = "100011"
				--else '0';

			--and not((s_EXMEMImm = '1') and (s_IDEXisMEMInstr = '1'))
			--and not((s_MEMWBImm = '1') and (s_IDEXisMEMInstr = '1'))
			
			------------------------------------------------------------------------------------------------
			
			o_ForwardMuxA <= "10" when (s_EXMEMRegWrite = '1' and s_EXMEMrd = s_IDEXrs and not(s_EXMEMrd = "00000")) 
                              	else "01" when (s_MEMWBRegWrite = '1' and s_MEMWBrd = s_IDEXrs and not(s_MEMWBrd = "00000"))
				else "00";

			o_ForwardMuxB <= "10" when (s_EXMEMRegWrite = '1' and s_EXMEMrd = s_IDEXrt and not(s_EXMEMrd = "00000") and s_IDEXImm = '0') 
				else "01" when (s_MEMWBRegWrite = '1' and s_MEMWBrd = s_IDEXrt and not(s_MEMWBrd = "00000") and s_IDEXImm = '0')
				else "00";

			o_ForwardBranchRs <= "10" when (s_IDEXRegWrite = '1' and s_IDEXrd = s_IFIDrs and not(s_IDEXrd = "00000")) 
                              	else "01" when (s_EXMEMRegWrite = '1' and s_EXMEMrd = s_IFIDrs and not(s_EXMEMrd = "00000"))
				else "00";

			o_ForwardBranchRt <= "10" when (s_IDEXRegWrite = '1' and s_IDEXrd = s_IFIDrt and not(s_IDEXrd = "00000")) 
				else "01" when (s_EXMEMRegWrite = '1' and s_EXMEMrd = s_IFIDrt and not(s_EXMEMrd = "00000"))
				else "00";

	
	
		
end mixed;