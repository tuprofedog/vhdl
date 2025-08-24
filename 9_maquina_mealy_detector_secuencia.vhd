library ieee;
use ieee.std_logic_1164.all;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity entradas is
	port(clk_in: in std_logic;
		 sw: in std_logic_vector(10 downto 0);
		 z:out std_logic);
end entradas;

architecture detector of entradas is 
type estados is (A,B,C,D,E,F);
signal edo_presente,edo_futuro: estados;
signal clkdiv: std_logic_vector(39 downto 0) := (others => '0');
signal clk_out: std_logic;
signal x: std_logic;
signal i: INTEGER := 10;
begin
	-- El clock
	process(clk_in)
	begin
		if rising_edge(clk_in) then
			clkdiv <= clkdiv + 1;
		end if;
	end process;
	
	clk_out <= clkdiv(27);


	process(sw,i,clk_out)
	begin
		if (clk_out'event and clk_out = '1') then
			x <= sw(i);
			
			if i /= 0 then
				i <= i - 1;
			else
				i <= 10;
			end if;
			
		end if;
	end process;

	process(edo_presente,x)
	begin
		case edo_presente is
			when A =>
				if x = '1' then
					edo_futuro <= B;
					z <= '0';
				else 
					edo_futuro <= A;
					z <= '0';
			    end if;
			when B =>
				if x = '0' then
					edo_futuro <= C;
					z <= '0';
				else 
					edo_futuro <= B;
					z <= '0';
			    end if;
			when C =>
				if x = '1' then
					edo_futuro <= D;
					z <= '0';
				else 
					edo_futuro <= A;
					z <= '0';
			    end if;
	   		when D =>
				if x = '1' then
					edo_futuro <= E;
					z <= '0';
				else 
					edo_futuro <= C;
					z <= '0';
			    end if;
		    when E =>
				if x = '0' then
					edo_futuro <= F;
					z <= '0';
				else 
					edo_futuro <= B;
					z <= '0';
			    end if;
			when F =>
				if x = '1' then
					edo_futuro <= F;
					z <= '1';
				else 
					edo_futuro <= F;
					z <= '1';
			    end if;
		end case;
	end process;

	process(clk_out)
	begin
		if(clk_out'event and clk_out = '1') then
			edo_presente <= edo_futuro;
		end if;
	end process;
end detector;
