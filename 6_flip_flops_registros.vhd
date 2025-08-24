
	library ieee;
	use ieee.std_logic_1164.all;

	------------------------------------------------------------------------------
	-- entidad (declarar entradas y salidas)
	------------------------------------------------------------------------------
	entity registros is

		-- entradas y salidas
		port( clk,clr: in std_logic;
			  ent: in std_logic_vector(3 downto 0);
			  ctrl: in std_logic_vector(1 downto 0);
			  sal: out std_logic_vector(3 downto 0) );

		-- asignacion manual de pines
		attribute pin_numbers of registros:
			entity is "clk:1 clr:3 ctrl(1):5 ctrl(0):6 ent(3):8 ent(2):9" &
					  " ent(1):10 ent(0):11 sal(3):14 sal(2):15 sal(1):16 sal(0):17";

	end entity;

	------------------------------------------------------------------------------
	-- arquitectura (funcionamiento)
	------------------------------------------------------------------------------
	architecture codigo of registros is
	begin

		process(clk,clr,ent,ctrl)
		begin

			if clr = '1' then
			
				sal <= "0000";

			elsif rising_edge(clk) then
				
				-- cargar dato
				if ctrl = "00" then
					sal(0) <= ent(0);
					sal(1) <= ent(1);
					sal(2) <= ent(2);
					sal(3) <= ent(3);

				-- mantener dato
				elsif ctrl = "01" then
					sal(0) <= sal(0);
					sal(1) <= sal(1);
					sal(2) <= sal(2);
					sal(3) <= sal(3);

				-- desplazamiento abajo
				elsif ctrl = "10" then
					sal(0) <= sal(1);
					sal(1) <= sal(2);
					sal(2) <= sal(3);
					sal(3) <= sal(0);

				-- desplazamiento arriba
				else
					sal(0) <= sal(3);
					sal(1) <= sal(0);
					sal(2) <= sal(1);
					sal(3) <= sal(2);

				end if;

			end if;

		end process;

	end architecture;
