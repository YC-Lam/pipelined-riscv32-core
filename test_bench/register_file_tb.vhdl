library ieee;
use ieee.std_logic_1164.all;

package ts is
    function to_string ( a: std_logic_vector) return string;
end package;

package body ts is
    function to_string ( a: std_logic_vector) return string is
        variable b : string (1 to a'length) := (others => NUL);
        variable stri : integer := 1; 
        begin
            for i in a'range loop
                b(stri) := std_logic'image(a((i)))(2);
            stri := stri+1;
            end loop;
        return b;
    end function;
end package body;
    
library ieee;
use ieee.std_logic_1164.all;

entity register_file_tb is
end register_file_tb;

architecture behaviour of register_file_tb is
    component register_file is port(
        outA        : out std_logic_vector(31 downto 0);
        outB        : out std_logic_vector(31 downto 0);
        input       : in  std_logic_vector(31 downto 0);
        writeEnable : in  std_logic;
        selA     : in  std_logic_vector(4 downto 0);
        selB     : in  std_logic_vector(4 downto 0);
        selD        : in  std_logic_vector(4 downto 0);
        clk         : in  std_logic
    );
    end component;

    signal clk, writeEnable: std_logic := '0';
    signal selA, selB, selD: std_logic_vector(4 downto 0) := (others => '0');
    signal input, outA, outB: std_logic_vector(31 downto 0);
begin
    -- instan
    uut: register_file port map(outA, outB, input, writeEnable, selA, selB, selD, clk);

    clk_gen: process
    begin
        loop
            clk <= '0';
            wait for 10 ns;
            clk <= '1';
            wait for 10 ns;
        end loop;
    end process;

    stimulus: process
    begin
        writeEnable <= '0';
        input <= (others => '0');
        wait until rising_edge(clk);

        -- write to register 1
        writeEnable <= '1';
        selD <= "00001";
        input <= x"FFFFFFFF";
        wait until rising_edge(clk);

        -- write to register 2
        writeEnable <= '1';
        selD <= "00010";
        input <= x"AAAAAAAA";
        wait until rising_edge(clk);

        -- read from reg 1 and 2
        writeEnable <= '0';
        selA <= "00001";
        selB <= "00010";
        wait until rising_edge(clk);

        assert outA=x"FFFFFFFF" report "reg1 incorrect value: "&work.ts.to_string(outA) severity error;
        assert outB=x"AAAAAAAA" report "reg2 incorrect value: "&work.ts.to_string(outB) severity error;

        selA <= "00000";
        wait for 10 ns;

        assert outA=x"00000000" report "x0 not zeros: "&work.ts.to_string(outA) severity error;

        report "finished" severity note;
        wait;
    end process;
end architecture;