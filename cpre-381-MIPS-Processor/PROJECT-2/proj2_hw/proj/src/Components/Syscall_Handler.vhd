-- Randolph Roman

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;  -- Added for arithmetic operations

entity Syscall_Handler is
  port( 	
	i_syscall        : in std_logic;
       	i_RegData       : in std_logic_vector(31 downto 0);
	i_functionReg   : in std_logic_vector(31 downto 0);
	i_Halt		: in std_logic;
       	o_Halt		: out std_logic
       );
end  Syscall_Handler;


architecture behavioral of Syscall_Handler is

signal functionCode: integer; 
signal data: integer; 
signal s_halt: std_logic;
signal ExitCode : integer := 10;
signal PrintInt : integer := 1;
signal PrintASCII : integer := 11;
signal test : std_logic;

begin

functionCode <= to_integer(signed(i_functionReg));
data <= to_integer(signed(i_RegData));

syscall : process(i_syscall, s_halt, functionCode, data, i_Halt)
begin

case i_syscall is 
     when '1' =>  -- Syscall is happening
          case functionCode is
                when 10 => --halts program
			s_halt <= '1';
			test <= '1'; 
                when 1 =>
			s_halt <= i_Halt;
			report "" & integer'image(data);
		when 11 =>
			s_halt <= i_Halt;
			report "" & character'val(data);
                when others => 
			s_halt <= i_Halt;
          end case;
     when others =>
	s_halt <= i_Halt;
end case;

o_Halt <= s_halt;
end process syscall;
end behavioral;
