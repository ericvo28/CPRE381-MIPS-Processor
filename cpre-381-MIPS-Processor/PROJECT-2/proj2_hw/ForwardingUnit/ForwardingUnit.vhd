library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity ForwardingUnit is
    port(
	i_IDEXrs	: in std_logic_vector(4 downto 0);
       	i_IDEXrt	: in std_logic_vector(4 downto 0);
	i_EXMEMrd	: in std_logic_vector(4 downto 0);
	i_MEMWBrd	: in std_logic_vector(4 downto 0);
	i_CTRLWB2	: in std_logic_vector(3 downto 0); -- EX/MEM WriteBack control signal 
	i_CTRLWB3	: in std_logic_vector(3 downto 0); -- MEM/WB WriteBack control signal
	o_ForwardMuxA	: out std_logic_vector(1 downto 0);
	o_ForwardMuxB	: out std_logic_vector(1 downto 0)
    );
end ForwardingUnit;



architecture mixed of ForwardingUnit is
	signal s_EXMEMRegWrite	: std_logic;
	signal s_MEMWBRegWrite	: std_logic;
	signal s_selForwardMuxA	:  std_logic_vector(1 downto 0); -- select signal for ForwardMuxA
	signal s_selForwardMuxB	:  std_logic_vector(1 downto 0); -- select Signal for ForwardMuxB
	signal s_ALUSrcA       : std_logic_vector(1 downto 0); -- output for ForwardMuxA
	signal s_ALUSrcB       : std_logic_vector(1 downto 0); -- output for ForwardMuxB



	component mux3t1_N is 
		generic(N : integer := 32);
		port( i_S          : in std_logic_vector(1 downto 0);
			i_D0         : in std_logic_vector(N-1 downto 0);
			i_D1         : in std_logic_vector(N-1 downto 0);
			i_D2         : in std_logic_vector(N-1 downto 0);
			o_O          : out std_logic_vector(N-1 downto 0));
	end component;


begin
	process(i_EXMEMrd, i_MEMWBrd)
		begin
			if(s_EXMEMRegWrite = '1' and i_EXMEMrd = i_IDEXrs and not(i_EXMEMrd = "00000")) then
				s_selForwardMuxA <= "10";
                        elsif(s_MEMWBRegWrite = '1' and i_MEMWBrd = i_IDEXrs and not(i_MEMWBrd = "00000")) then
				s_selForwardMuxA <= "01";
                        else
                                s_selForwardMuxA <= "00";
                        end if;

			if(s_EXMEMRegWrite = '1' and i_EXMEMrd = i_IDEXrt and not(i_EXMEMrd = "00000")) then
				s_selForwardMuxB <= "10";

			elsif(s_MEMWBRegWrite = '1' and i_MEMWBrd = i_IDEXrt and not(i_MEMWBrd = "00000")) then
				s_selForwardMuxB <= "10";
			else
				s_selForwardMuxB <= "00";
			end if;

			o_ForwardMuxA	<= s_selForwardMuxA;
			o_ForwardMuxB	<= s_selForwardMuxB;
	end process;

	-- I THINK THIS ACTUALLY GOES INTO THE TOP LEVEL BUT IDK TBH BUT I'M GONNA KEEP IT UNTIL WE HAVE TO ADD IT TO THE PROCESSOR
	-- YEAH NOW I'M 90% POSITIVE SO I'M GONNA DESIGN THIS SO WE CAN JUST PASTE IT INTO THE TOP LEVEL 
	
	
		
end mixed;