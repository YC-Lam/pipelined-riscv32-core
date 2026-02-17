library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity idif_gate is
  port (
    clk: in std_logic;
    reset_n: in std_logic;
    stall: in std_logic;

    if_inst_pc: in std_logic_vector(31 downto 0);
    if_inst_data: in std_logic_vector(31 downto 0);
    if_inst_ready: in std_logic;
    if_branch_en: out std_logic;
    if_branch_addr: out std_logic_vector(31 downto 0);

    id_inst_pc: out std_logic_vector(31 downto 0);
    id_inst_data: out std_logic_vector(31 downto 0);
    id_inst_ready: out std_logic;
    id_branch_en: in std_logic;
    id_branch_addr: in std_logic_vector(31 downto 0);
) ;
end idif_gate ;

architecture arch of idif_gate is
begin

    -- bypass
    if_branch_en <= id_branch_en;
    if_branch_addr <= id_branch_addr;

    process(clk)
    begin
        if rising_edge(clk) then
            -- reset
            if reset_n = '0' then
                id_inst_pc <= (others => '0');
                id_inst_data <= "00000000000000000000000000010011";
                id_inst_ready <= '0';

            elsif stall = '0' then
                id_inst_pc <= if_inst_pc;
                id_inst_data <= if_inst_data;
                id_inst_ready <= if_inst_ready;
            end if;
        end if;
    end process ;

end architecture ; -- arch