
	library ieee;
	use ieee.std_logic_1164.all;

	------------------------------------------------------------------------------
	-- entidad (declarar entradas y salidas)
	------------------------------------------------------------------------------
	entity ejemplo2 is

		-- entradas y salidas
		port( a,b,c: in std_logic_vector(2 downto 0);
			  selector: in std_logic_vector(1 downto 0);
			  x,y,z: out std_logic);

		-- asignacion manual de pines
		attribute pin_numbers of ejemplo2:
			entity is "a(2):2 a(1):3 a(0):4 b(2):5 b(1):6 b(0):7 c(2):8 c(1):9 c(0):10" &
					  " selector(1):13 selector(0):14 x:16 y:17 z:18";

	end entity;

	------------------------------------------------------------------------------
	-- arquitectura (funcionamiento)
	------------------------------------------------------------------------------
	architecture codigo of ejemplo2 is
	begin

		-- Multiplexor
		process(selector,a,b,c)
		begin
			
			if selector = "00" then
				x <= '0';
				y <= '0';
				z <= '0';
			elsif selector = "01" then
				x <= a(2);
				y <= a(1);
				z <= a(0);
			elsif selector = "10" then
				x <= b(2);
				y <= b(1);
				z <= b(0);
			else
				x <= c(2);
				y <= c(1);
				z <= c(0);
			end if;

		end process;

	end architecture;
