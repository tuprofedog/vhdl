
	library ieee;
	use ieee.std_logic_1164.all;

	------------------------------------------------------------------------------
	-- entidad (declarar entradas y salidas)
	------------------------------------------------------------------------------
	entity sumadorRestador is

		-- entradas y salidas
		port( a,b,cin: in std_logic;
			  sumaM,coutM: out std_logic;
			  sumaC,coutC: out std_logic);

		-- asignacion manual de pines
		attribute pin_numbers of sumadorRestador:
			entity is "a:2 b:3 cin:4 sumaM:14 coutM:15 sumaC:17 coutC:18";

	end entity;

	------------------------------------------------------------------------------
	-- arquitectura (funcionamiento)
	------------------------------------------------------------------------------
	architecture codigo of sumadorRestador is
	begin

		-- medio sumador
		sumaM <= a xor b;
		coutM <= a and b;

		-- sumador completo
		sumaC <= a xor b xor cin;
		coutC <= (b and cin) or (a and b) or (a and cin);

	end architecture;
