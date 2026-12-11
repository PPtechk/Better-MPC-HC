; (C) 2009-2015 see Authors.txt
;
; This file is part of MPC-HC.
;
; MPC-HC is free software; you can redistribute it and/or modify
; it under the terms of the GNU General Public License as published by
; the Free Software Foundation; either version 3 of the License, or
; (at your option) any later version.
;
; MPC-HC is distributed in the hope that it will be useful,
; but WITHOUT ANY WARRANTY; without even the implied warranty of
; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
; GNU General Public License for more details.
;
; You should have received a copy of the GNU General Public License
; along with this program.  If not, see <http://www.gnu.org/licenses/>.


; Do NOT translate your language's name
; Do NOT translate [name]/[ver]
; Do NOT change the langid  <http://msdn.microsoft.com/en-us/goglobal/bb964664.aspx?>
; Do NOT change the file encoding; it must be UTF-8 Signature
; Keep the translations close to the English strings
; comp=component, msg=Message, tsk=Task


[Messages]
; English
WelcomeLabel1=[name/ver]
en.WelcomeLabel2=This will install [name] on your computer.%n%nIt is recommended that you close all other applications before continuing.
en.WinVersionTooLowError=[name] requires Windows XP Service Pack 3 or newer to run.


[CustomMessages]
; English
en.langid=00000000
en.comp_mpciconlib=Icon Library
en.comp_mpcresources=Translations
en.dp_Caption=Default player
en.dp_Description=Do you want Better MPC-HC to be your default player?
en.dp_SubCaption=Windows only lets you choose the default apps yourself. With Yes, Better MPC-HC registers every file type it can play, then opens its page in Settings > Apps > Default apps, where you can switch the file types to it. Later you can do the same with File > Set as Default Player.
en.dp_No=No
en.dp_Registering=Registering the file types...
en.dp_Yes=Yes, make Better MPC-HC the default player
en.msg_DeleteSettings=Do you also want to delete Better MPC-HC settings?%n%nIf you plan on installing Better MPC-HC again then you do not have to delete them.
#if defined(sse_required)
en.msg_simd_sse=This build of Better MPC-HC requires a CPU with SSE extension support.%n%nYour CPU does not have those capabilities.
#elif defined(sse2_required)
en.msg_simd_sse2=This build of Better MPC-HC requires a CPU with SSE2 extension support.%n%nYour CPU does not have those capabilities.
#endif
en.run_DownloadToolbarImages=Visit our Wiki page to download toolbar images
en.tsk_AllUsers=For all users
en.tsk_CurrentUser=For the current user only
en.tsk_Other=Other tasks:
en.tsk_ResetSettings=Reset settings
en.types_DefaultInstallation=Default installation
en.types_CustomInstallation=Custom installation
en.ViewChangelog=View Changelog


#if localize == "true"
  #include "custom_messages_translated.iss"
#endif
