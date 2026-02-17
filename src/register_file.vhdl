library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity register_file is
  port (
    clk: in std_logic;
    reset_n: in std_logic;

    xs1, xs2, xd: in std_logic_vector(4 downto 0);

    xd_input: in std_logic_vector(31 downto 0);
    xd_write_en: in std_logic;
    xs1_out, xs2_out: out std_logic_vector(31 downto 0)
  ) ;
end register_file ;

architecture behavioural of register_file is
    type registers_t is array (31 downto 0) of std_logic_vector(31 downto 0);
    signal registers: registers_t;
begin

    xs1_out <= registers(to_integer(unsigned(xs1_sel)));
    xs2_out <= registers(to_integer(unsigned(xs2_sel)));

    process(clk) is
    begin
        if rising_edge(clk) then
            -- write register
            if (xd_write_en = '1' and xd_sel /= "00000") then
                registers(to_integer(unsigned(xd_sel))) <= xd_input;
            end if;
        end if;
    end process ;
end architecture ;