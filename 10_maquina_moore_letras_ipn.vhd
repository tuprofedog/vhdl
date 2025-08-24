library ieee;
use ieee.std_logic_1164.all;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity entradas is
	port(clk_in:in std_logic;
		 anillo:out std_logic_vector(2 downto 0);
		 z:out std_logic_vector(6 downto 0));
end entradas;

architecture letras of entradas is 
type estados is (I,P,N);
signal clkdiv: std_logic_vector(39 downto 0) := (others => '0');
signal clk_out: std_logic;
signal edo_presente,edo_futuro: estados;
signal x: std_logic;
begin

	-- El clock
	process(clk_in)
	begin
		if rising_edge(clk_in) then
			clkdiv <= clkdiv + 1;
		end if;
	end process;
	
	clk_out <= clkdiv(27);
	
	process(x,clk_out)
	begin
		if (clk_out'event and clk_out = '1') then
			x <= '1';
		end if;
	end process;

	process(edo_presente,x)
	begin
		case edo_presente is
			when I =>
				if x = '1' then
					edo_futuro <= P;
					anillo <= "101";
					z <= "0011000";
				else 
					edo_futuro <= I;
					anillo <= "110";
					z <= "1001111";
			    end if;
			when P =>
				if x = '1' then
					edo_futuro <= N;
					anillo <= "011";
					z <= "1101010";
				else 
					edo_futuro <= P;
					anillo <= "101";
					z <= "0011000";
			    end if;
			when N =>
				if x = '1' then
					edo_futuro <= I;
					anillo <= "110";
					z <= "1001111";
				else 
					edo_futuro <= N;
					anillo <= "001";
					z <= "1101010";
			    end if;
		end case;
	end process;

	process(clk_out)
	begin
		if(clk_out'event and clk_out = '1') then
			edo_presente <= edo_futuro;
		end if;
	end process;
end letras;