#include "FreelaGameMode.h"
#include "FreelaFPSCharacter.h"

AFreelaGameMode::AFreelaGameMode()
{
    DefaultPawnClass = AFreelaFPSCharacter::StaticClass();
}
