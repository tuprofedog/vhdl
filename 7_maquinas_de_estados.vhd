
	library ieee;
	use ieee.std_logic_1164.all;

	------------------------------------------------------------------------------
	-- entidad (declarar entradas y salidas)
	------------------------------------------------------------------------------
	entity maquinaEdos is

		-- entradas y salidas
		port( clk,parar: in std_logic;
			  num: out std_logic_vector(2 downto 0));

		-- asignacion manual de pines
		attribute pin_numbers of maquinaEdos:
			entity is "clk:1 parar:3 num(2):14 num(1):15 num(0):16";

	end entity;

	------------------------------------------------------------------------------
	-- arquitectura (funcionamiento)
	------------------------------------------------------------------------------
	architecture codigo of maquinaEdos is

		type estados is (c1,c2,c3,c4,c5,c6);
		signal edo_presente,edo_futuro: estados;

	begin

		----------------------------------------------------------------------
		-- Cambio de estados
		----------------------------------------------------------------------
		process(clk)
		begin

			if rising_edge(clk) then
				edo_presente <= edo_futuro;
			end if;

		end process;

		----------------------------------------------------------------------
		-- Maquina de estados
		----------------------------------------------------------------------
		process(edo_presente,parar)
		begin

			case edo_presente is
				when c1 =>
					
					if parar = '0' then
						edo_futuro <= c2;
						num <= "001";
					else
						edo_futuro <= c6;
						num <= "110";
					end if;

				when c2 =>

					if parar = '0' then
						edo_futuro <= c3;
						num <= "010";
					else
						edo_futuro <= c6;
						num <= "110";
					end if;

				when c3 =>

					if parar = '0' then
						edo_futuro <= c4;
						num <= "011";
					else
						edo_futuro <= c6;
						num <= "110";
					end if;

				when c4 =>

					if parar = '0' then
						edo_futuro <= c5;
						num <= "100";
					else
						edo_futuro <= c6;
						num <= "110";
					end if;	

				when c5 =>

					if parar = '0' then
						edo_futuro <= c6;
						num <= "101";
					else
						edo_futuro <= c6;
						num <= "110";
					end if;

				when c6 =>

					if parar = '0' then
						edo_futuro <= c1;
						num <= "110";
					else
						edo_futuro <= c6;
						num <= "110";
					end if;

			end case;

		end process;

	end architecture;
