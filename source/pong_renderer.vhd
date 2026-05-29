library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library work;
use work.pong_pkg.all;

entity pong_renderer is
    port (
        left_paddle_y  : in position_t;
        right_paddle_y : in position_t;

        ball_x : in position_t;
        ball_y : in position_t;

        pixel_x   : in unsigned(9 downto 0);
        pixel_y   : in unsigned(9 downto 0);
        video_on  : in std_logic;

        color : out color_t
    );
end entity pong_renderer;

architecture rtl of pong_renderer is
begin

    process (video_on, pixel_x, pixel_y, ball_x, ball_y, left_paddle_y, right_paddle_y)
    begin
        if video_on = '0' then
            color <= COLOR_BACKGROUND;
        else
            color <= COLOR_BACKGROUND;

            -- render left paddle
            if
                pixel_x >= LEFT_PADDLE_X - (PADDLE_WIDTH / 2) and
                pixel_x <  LEFT_PADDLE_X + (PADDLE_WIDTH / 2) and
                pixel_y >= left_paddle_y - (PADDLE_HEIGHT / 2) and
                pixel_y <  left_paddle_y + (PADDLE_HEIGHT / 2)
            then
                color <= COLOR_PADDLE;
            end if;

            -- render right paddle
            if
                pixel_x >= RIGHT_PADDLE_X - (PADDLE_WIDTH / 2) and
                pixel_x <  RIGHT_PADDLE_X + (PADDLE_WIDTH / 2) and
                pixel_y >= right_paddle_y - (PADDLE_HEIGHT / 2) and
                pixel_y <  right_paddle_y + (PADDLE_HEIGHT / 2)
            then
                color <= COLOR_PADDLE;
            end if;

            -- render ball
            if
                pixel_x >= ball_x - (BALL_SIZE / 2) and
                pixel_x <  ball_x + (BALL_SIZE / 2) and
                pixel_y >= ball_y - (BALL_SIZE / 2) and
                pixel_y <  ball_y + (BALL_SIZE / 2)
            then
                color <= COLOR_BALL;
            end if;
        end if;
    end process;

end architecture rtl;
