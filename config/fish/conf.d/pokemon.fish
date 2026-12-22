if status is-interactive
    function __pokemon_once --on-event fish_prompt
        functions -e __pokemon_once

        if type -q krabby
            krabby random 1,3,6 --no-title -s
        end
    end
end

#if status is-interactive
#    function __fastfetch_once --on-event fish_prompt
#        functions -e __fastfetch_once
#        if type -q fastfetch
#            fastfetch
#        end
#    end
#end
