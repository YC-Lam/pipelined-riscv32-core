library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity decoder is
  port (
    instruction: in std_logic_vector (31 downto 0);
    alu_op: out std_logic_vector (7 downto 0);
    imm_data: out std_logic_vector (32 downto 0);
    xs1, xs2, xd: out std_logic_vector (4 downto 0)
  ) ;
end decoder;

architecture behavioural of decoder is
begin
    process(instruction)
    begin
        -- add, and, or, sll, slt, sltu, sra, srl, sub, xor
        if (instruction(6 downto 0) = "0110011") then
            -- extract variables
            xs1 <= instruction(19 downto 15);
            xs2 <= instruction(24 downto 20);
            xd <= instruction(11 downto 7);

            if (instruction(31 downto 25) = "0000000") then
                with instruction(14 downto 12) select alu_op <= 
                    "00000001" when "000", -- add
                    "00000010" when "111", -- and
                    "00000011" when "110", -- or
                    "00000100" when "001", -- sll
                    "00000101" when "010", -- slt
                    "00000110" when "011", -- sltu
                    "00000111" when "101", -- srl
                    "00001000" when "100", -- xor
                    "00000000" when others;
            elsif (instruction(31 downto 25) = "0100000") then
                with instruction(14 downto 12) select alu_op <= 
                    "00001001" when "000", -- sub
                    "00001010" when "101", -- sra
                    "00000000" when others;
            else
                alu_op <= "00000000";
            end if;
        -- addi, andi, ori, slli, slti, sltiu, xori, srai, srli
        elsif (instruction(6 downto 0) = "0010011") then
            -- extract variables
            xs1 <= instruction(19 downto 15);
            xd <= instruction(11 downto 7);

            if (instruction(14 downto 12) = "101") then
                imm_data <= (others => '0') & instruction(24 downto 20);
                with instruction(31 downto 25) select alu_op <=
                    "00001011" when "0000000", -- srli
                    "00001100" when "0100000", -- srai
                    "00000000" when others;
            elsif (instruction(14 downto 12) = "001") then
                imm_data <= (others => '0') & instruction(24 downto 20);
                alu_op <= "00001101"; -- slli
            else
                imm_data <= std_logic_vector(resize(signed(instruction(31 downto 20)), 32));
                with instruction(14 downto 12) select alu_op <=
                "00001110" when "000", -- addi
                "00001111" when "111", -- andi
                "00010000" when "110", -- ori
                "00010001" when "001", -- slli
                "00010010" when "010", -- slti
                "00010011" when "011", -- sltiu
                "00010100" when "100", -- xori
                "00000000" when others;
            end if;

        -- auipc
        elsif (instruction(6 downto 0) = "0010111") then
            -- extract variables
            imm_data <= instruction(31 downto 12) & (others => '0');
            xd <= instruction(11 downto 7);
            alu_op <= "00010101"; -- auipc

        -- beq, bge, bgeu, blt, bltu, bne,  
        elsif (instruction(6 downto 0) = "1100011") then
            -- extract variables
            imm_data <= std_logic_vector(resize(signed(instruction(31) & instruction(7) & instruction(30 downto 25) & instruction(11 downto 8) & '0'), 32));
            xs1 <= instruction(19 downto 15);
            xs2 <= instruction(24 downto 20);

            with instruction(14 downto 12) select alu_op <=
                "00010110" when "000", -- beq
                "00010111" when "101", -- bge
                "00011000" when "111", -- bgeu
                "00011001" when "100", -- blt
                "00011010" when "110", -- bltu
                "00011011" when "001", -- bne
                "00000000" when others;
        -- ebreak
        elsif (instruction = "00000000000100000000000001110011") then
            alu_op <= "00011100"; --ebreak
        -- ecall
        elsif (instruction = "00000000000000000000000001110011") then
            alu_op <= "00011101"; -- ecall
        -- fence.tso, fence
        elsif (instruction(6 downto 0) = "0001111") then
            -- extract variables
            imm_data = (others => '0') & instruction(31 downto 20);
            xs1 <= instruction(19 downto 15);
            xd <= instruction(11 downto 7);

            if (instruction(14 downto 12) = "000") then
                if (instruction(31 downto 20) = "100000110011") then
                    alu_op <= "00011110"; -- fence.tso
                else
                    alu_op <= "00011111"; -- fence
                end if;
            else
                alu_op <= "00000000";
            end if;
        -- jal
        elsif (instruction(6 downto 0) = "1101111") then
            -- extract variables
            imm_data <= std_logic_vector(resize(signed(instruction(31) & instruction(19 downto 12) & instruction(20) & instruction(30 downto 21) & '0'), 32));
            xd <= instruction(11 downto 7);
            alu_op <= "00100000"; -- jal

        -- jalr
        elsif (instruction(6 downto 0) = "1100111") then
            imm_data <= std_logic_vector(resize(signed(instruction(31 downto 20)), 32));
            xs1 <= instruction(19 downto 15);
            xd <= instruction(11 downto 7);

            with instruction(14 downto 12) select alu_op <=
                "00100001" when "000", -- jalr
                "00000000" when others;

        -- lb, lbu, lh, lhu, lw
        elsif (instruction(6 downto 0) = "0000011") then
            imm_data <= std_logic_vector(resize(signed(instruction(31 downto 20)), 32));
            xs1 <= instruction(19 downto 15);
            xd <= instruction(11 downto 7);

            with instruction(14 downto 12) select alu_op <=
                "00100010" when "000", -- lb
                "00100011" when "100", -- lbu
                "00100100" when "001", -- lh
                "00100101" when "101", -- lhu
                "00100110" when "010", -- lw
                "00000000" when others;
        --  lui
        elsif (instruction(6 downto 0) = "0110111") then
            imm_data = instruction(31 downto 12) & "000000000000";
            xd <= instruction(11 downto 7);
            alu_op <= "00100111"; -- lui
        -- sb, sh, sw
        elsif (instruction(6 downto 0) = "0100011") then
            imm_data <= std_logic_vector(resize(signed(instruction(31 downto 25) & instruction(11 downto 7)), 32));
            xs1 <= instruction(19 downto 15);
            xs2 <= instruction(24 downto 20);

            with instruction(14 downto 12) select alu_op <=
                "00101000" when "000", -- sb
                "00101001" when "001", -- sh
                "00101010" when "010", -- sw
                "00000000" when others;
        else
            alu_op <= "00000000";
            imm_data <= (others => '0');
            xs1 <= (others => '0');
            xs2 <= (others => '0');
            xd <= (others => '0');
        end if;
    end process; -- identifier
end architecture ; -- arch