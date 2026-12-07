##
#  Copyright (c) 2011 - 2022, ARM Limited. All rights reserved.
#  Copyright (c) 2014, Linaro Limited. All rights reserved.
#  Copyright (c) 2015 - 2020, Intel Corporation. All rights reserved.
#  Copyright (c) 2018, Bingxing Wang. All rights reserved.
#  Copyright (c) Microsoft Corporation.
#
#  SPDX-License-Identifier: BSD-2-Clause-Patent
##
#
#  Samsung Galaxy Tab S7+ Wi-Fi (SM-T970, gts7xlwifi), Qualcomm SM8250-AB (kona).
#  Derived from Platforms/Samsung/r8qPkg (Galaxy S20 FE, SM8250) in
#  Project-Silicium/Mu-Silicium. See README.md for which values are verified on a
#  real SM-T970 and which are still inherited assumptions.
##

################################################################################
#
# Defines Section - statements that will be processed to create a Makefile.
#
################################################################################
[Defines]
  PLATFORM_NAME                  = gts7xlwifi
  PLATFORM_GUID                  = 89ABECA0-1853-41B2-A097-F383CEB97660
  PLATFORM_VERSION               = 0.1
  DSC_SPECIFICATION              = 0x00010005
  OUTPUT_DIRECTORY               = Build/gts7xlwifiPkg
  SUPPORTED_ARCHITECTURES        = AARCH64
  BUILD_TARGETS                  = RELEASE|DEBUG
  SKUID_IDENTIFIER               = DEFAULT
  FLASH_DEFINITION               = gts7xlwifiPkg/gts7xlwifi.fdf
  USE_CUSTOM_DISPLAY_DRIVER      = 0

  #
  # 0 = SM8250
  # 1 = SM8250-AB
  # 2 = SM8250-AC
  #
  # SM-T970 is Snapdragon 865+ = SM8250-AB.
  #
  SOC_TYPE                       = 1

!include KonaPkg/KonaPkg.dsc.inc

[PcdsFixedAtBuild]
  #
  # DDR Memory
  #
  gArmTokenSpaceGuid.PcdSystemMemoryBase|0x80000000

  #
  # UEFI Stack
  #
  gArmPlatformTokenSpaceGuid.PcdCPUCoresStackBase|0x9FF90000
  gArmPlatformTokenSpaceGuid.PcdCPUCorePrimaryStackSize|0x40000

  #
  # SMBIOS
  #
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemManufacturer|"Samsung"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemRetailModel|"gts7xlwifi"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemModel|"Galaxy Tab S7+"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemRetailSku|"Galaxy_Tab_S7_Plus_gts7xlwifi"
  gSiliciumPkgTokenSpaceGuid.PcdSmbiosSystemBoardModel|"Galaxy Tab S7+"

  #
  # Simple Frame Buffer
  #
  # Panel: ss_dsi_panel_S6TUUM3_AMSA24VU01_WQXGA, dual-DSI, 1752x2800 native.
  # Verified on an SM-T970 (revision 6) on 2026-12-06.
  # 1752 * 2800 * 4 = 0x012B6A00 bytes, which fits the 0x02400000 "Display
  # Reserved" window inherited from r8q at 0x9C000000.
  #
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferWidth|1752
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferHeight|2800
  gSiliciumPkgTokenSpaceGuid.PcdFrameBufferColorDepth|32

  #
  # Platform PEI
  #
  gQcomPkgTokenSpaceGuid.PcdPlatformType|"LA"

[LibraryClasses]
  #
  # Memory Libraries
  #
  MemoryMapLib|gts7xlwifiPkg/Library/MemoryMapLib/MemoryMapLib.inf

  #
  # QCOM Libraries
  #
  ConfigurationMapLib|gts7xlwifiPkg/Library/ConfigurationMapLib/ConfigurationMapLib.inf

[Components]
  #
  # ACPI Tables
  #
  #gts7xlwifi/AcpiTables.inf
