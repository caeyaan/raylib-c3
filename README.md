# raylib-c3
Raylib 6.2 bindings for C3.

Sadly in C3 you don't get PascalCase functions, so i decided to make it camelCase instead.

Copy the file in your C3 src/ directory, then use it like this:
```C3
import rl;

fn int main(String[] args)
{
    rl::initWindow(800, 600, "bob");
    rl::setTargetFPS(60);
    while (!rl::windowShouldClose())
    {
        if (rl::isKeyPressed(rl::Key.KEY_F)) rl::toggleFullscreen();
        rl::beginDrawing();
            rl::clearBackground(rl::getColor(0x000000FF));
            rl::drawText("Hello", 40, 36, 48, rl::getColor(0xFFFFFFFF));
        rl::endDrawing();
    }
    rl::closeWindow();
    return 0;
}
```
I should mention better projects exist. I'm still sharing it because I made it by hand...
