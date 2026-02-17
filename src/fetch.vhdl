library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity FetchStage is
  port (
    clk: in std_logic; -- core clock
    reset_n: in std_logic; -- reset

    pipeline_stall: in std_logic;
    pipeline_flush: out std_logic;

    pc_write: in std_logic; -- pc write enable
    pc_data: in std_logic_vector(31 downto 0); -- pc write data

    instruction_ready: out std_logic;
    instruction_pc: out std_logic_vector(31 downto 0);
    instruction: out std_logic_vector(31 downto 0);
    
    hready: in std_logic; -- AHB ready
    hresp: in std_logic; -- AHB response
    hrdata: in std_logic_vector(31 downto 0); -- AHB read data

    haddr: out std_logic_vector(31 downto 0);  -- AHB address
    hwrite: out std_logic; -- AHB write enable
    hsize: out std_logic_vector(2 downto 0); -- AHB read/write size
    hburset: out std_logic_vector(2 downto 0); -- AHB burst mode
    hprot: out std_logic_vector(3 downto 0); -- AHB protect
    htrans: out std_logic_vector(1 downto 0); -- AHB trans
    hmastlock: out std_logic; -- AHB master lock
    hwdata: out std_logic_vector(31 downto 0) -- AHB write data
  ) ;
end FetchStage ;

architecture Behavioural of FetchStage is
    signal pc: unsigned(31 downto 0);
    signal pc_update: std_logic; -- '1' when first clock after reset

    signal pipeline_flush_counter: integer range 0 to 3;
begin
    -- hard wire read address to pc
    haddr <= std_logic_vector(pc) when pc_write = '0' else pc_data;
    -- IDLE if stall, NONSEQ otherwise
    htrans <= "00" when pipeline_stall = '1' else "10";
    -- pipeline flushing
    pipeline_flush <= '0' when pipeline_flush_counter = 0 else '1';

    -- instruction pc
    instruction_pc <= pc_data when pc_write = '0' else std_logic_vector(pc - 4);

    process(clk)
    begin
        if rising_edge(clk) then
            if reset_n = '0' then
                -- reset
                pc <= 0;
                pc_update <= '1';

                instruction_buffer <= "00000000000000000000000000010011";
                instruction_buffer_full <= '0';
                inst_valid_shift_reg <= "100";

                pipeline_flush_counter <= 0;
                pipeline_stall <= '0';
                
                instruction <= "00000000000000000000000000010011";
                instruction_ready <= '0';

                hwrite <= '0';
                hsize <= "010";
                hburset <= "000";
                hmastlock <= '0';
                hprot <= "0000";
                hwdata <= (others => '0');

            elsif pipeline_stall then
                -- pipeline is stalled

                -- AHB should be IDLE
                instruction <= "00000000000000000000000000010011";
                instruction_ready <= '0';

            elsif hready = '1' then
                -- the next instruction is ready

                -- fetch next instruction
                instruction <= hrdata;
                instruction_ready <= '1';
                
                if pipeline_flush /= 0 then
                    -- pipeline is flushing
                    -- ignore pc write request
                    pipeline_flush_counter <= pipeline_flush_counter - 1;
                    -- increment pc
                    pc <= pc + 4;

                elsif (pc_write = '1') then
                    -- write pc
                    pc <= unsigned(pc_data) + 4;
                    pipeline_flush_counter <= 4;
                    -- clear prefetch buffer
                    instruction_buffer_full <= 0;
                else
                    -- increment pc
                    pc <= pc + 4;
                end if;
            else
                -- next instruction is not ready

                -- fetch next instruction from buffer
                instruction_ready <= '0';

                if pc_update = '1' then
                    pc <= pc + 4;
                    pc_update <= '0';
                end if;
            end if;

        end if;
    end process ;
end architecture ; -- arch