#include "FreelaFPSCharacter.h"
#include "Camera/CameraComponent.h"
#include "Components/CapsuleComponent.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "GameFramework/PlayerController.h"

AFreelaFPSCharacter::AFreelaFPSCharacter()
{
    PrimaryActorTick.bCanEverTick = false;
    GetCapsuleComponent()->InitCapsuleSize(42.0f, 96.0f);
    bUseControllerRotationYaw = true;
    GetCharacterMovement()->bOrientRotationToMovement = false;
    GetCharacterMovement()->MaxWalkSpeed = 360.0f;

    FirstPersonCamera = CreateDefaultSubobject<UCameraComponent>(TEXT("FirstPersonCamera"));
    FirstPersonCamera->SetupAttachment(GetCapsuleComponent());
    FirstPersonCamera->SetRelativeLocation(FVector(0.0f, 0.0f, 64.0f));
    FirstPersonCamera->bUsePawnControlRotation = true;
}

void AFreelaFPSCharacter::SetupPlayerInputComponent(UInputComponent* PlayerInputComponent)
{
    Super::SetupPlayerInputComponent(PlayerInputComponent);
    PlayerInputComponent->BindAxis(TEXT("MoveForward"), this, &AFreelaFPSCharacter::MoveForward);
    PlayerInputComponent->BindAxis(TEXT("MoveRight"), this, &AFreelaFPSCharacter::MoveRight);
    PlayerInputComponent->BindAxis(TEXT("Turn"), this, &AFreelaFPSCharacter::Turn);
    PlayerInputComponent->BindAxis(TEXT("LookUp"), this, &AFreelaFPSCharacter::LookUp);
}

void AFreelaFPSCharacter::MoveForward(float Value)
{
    if (Controller && FMath::Abs(Value) > KINDA_SMALL_NUMBER)
        AddMovementInput(GetActorForwardVector(), Value);
}

void AFreelaFPSCharacter::MoveRight(float Value)
{
    if (Controller && FMath::Abs(Value) > KINDA_SMALL_NUMBER)
        AddMovementInput(GetActorRightVector(), Value);
}

void AFreelaFPSCharacter::Turn(float Value) { AddControllerYawInput(Value); }
void AFreelaFPSCharacter::LookUp(float Value) { AddControllerPitchInput(Value); }
