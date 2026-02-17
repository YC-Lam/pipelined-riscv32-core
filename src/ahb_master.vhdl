library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ahb_master is
  port (
    clk: in std_logic; -- core clock
    reset_n: in std_logic; -- core reset

    addr: in std_logic_vector(31 downto 0);
    write_en: in std_logic; -- '1' for write '0' for read
    write_data: in std_logic_vector(31 downto 0);
    read_data: out std_logic_vector(31 downto 0);
    rw_ready: out std_logic;
    rw_done: out std_logic;

    hready: in std_logic;
    hresp: in std_logic;
    hrdata: in std_logic_vector(31 downto 0);

    haddr: out std_logic_vector(31 downto 0);
    hwrite: out std_logic;
    hsize: out std_logic_vector(2 downto 0);
    hburset: out std_logic_vector(2 downto 0);
    hprot: out std_logic_vector(3 downto 0);
    htrans: out std_logic_vector(1 downto 0);
    hmastlock: out std_logic;
    hwdata: out std_logic_vector(31 downto 0)
  );
end ahb_master ;

architecture arch of ahb_master is
    type state_t is (
        state_idle,
        state_write_data, 
        state_wait_write, 
        state_read_data, 
        state_wait_read
    );
    signal state: state_t;
begin
    AHB : process(clk)
    begin
        if rising_edge(clk) then
            haddr <= addr;
            hwrite <= write_addr;

            rw_ready <= hready;

            if (reset_n = '0') then
                rw_ready <= '1';
                rw_done <= '0';

            elsif (state = state_write_data) then
                -- forward write data
                hwdata <= write_data;
                state <= state_wait_write;

            elsif (state = state_wait_write) then
                -- wait until hready
                if (hready = '1') then
                    rw_done <= '1';

                    if (write_en = '1') then
                        state <= state_write_data;
                    else
                        state <= state_read_data;
                    end if;
                end if;

            elsif (state = state_read_data) then
                -- do nothing
                state <= state_wait_read;

            elsif (state = state_wait_read) then
                -- wait until hready
                if (hready = '1') then
                    read_data <= hrdata;
                    rw_done <= '1';

                    if (write_en = '1') then
                        state <= state_write_data;
                    else
                        state <= state_read_data;
                    end if;
                end if;
            end if;

        end if;
    end process ; -- AHB
end architecture ; -- arch