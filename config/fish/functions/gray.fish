function gray --description "Compile C++ source with Raylib linker flags"
    g++ -std=c++23 -Wall -Wextra $argv -lraylib -lGL -lm -lpthread -ldl -lrt -lX11
end
