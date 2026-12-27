#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "FreelaFPSCharacter.generated.h"

class UCameraComponent;

UCLASS()
class FREELAUNREAL_API AFreelaFPSCharacter : public ACharacter
{
    GENERATED_BODY()

public:
    AFreelaFPSCharacter();

protected:
    virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;

private:
    UPROPERTY(VisibleAnywhere, Category = "Camera")
    TObjectPtr<UCameraComponent> FirstPersonCamera;

    void MoveForward(float Value);
    void MoveRight(float Value);
    void Turn(float Value);
    void LookUp(float Value);
};
