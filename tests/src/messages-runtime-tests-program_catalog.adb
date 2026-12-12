with Ada.Directories;
with Ada.Streams.Stream_IO;

with AUnit.Assertions;

with Messages.Arguments;
with Messages.Program_Catalog;

--  Messages.Program_Catalog: a program's catalogue, rendered with and
--  without placeholder arguments.
package body Messages.Runtime.Tests.Program_Catalog is

   use AUnit.Assertions;

   Path : constant String := "program_catalog_fixture.catalog";

   function Catalog_Path return String is (Path);
   function Native_Locale return String is ("en");

   package Catalog is new Messages.Program_Catalog (Catalog_Path, Native_Locale);

   procedure Test_Text
     (T : in out AUnit.Test_Cases.Test_Case'Class);

   overriding
   function Name (T : Test_Case) return AUnit.Message_String is
      pragma Unreferenced (T);
   begin
      return AUnit.Format ("program catalogue text");
   end Name;

   overriding
   procedure Register_Tests (T : in out Test_Case) is
   begin
      AUnit.Test_Cases.Registration.Register_Routine
        (T, Test_Text'Access,
         "a key renders, with its placeholders filled from arguments; an unknown key comes back");
   end Register_Tests;

   procedure Test_Text
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      LF   : constant Character := ASCII.LF;
      Text : constant String :=
        "default_locale = en" & LF
        & "en.plain = ""Plain text""" & LF
        & "en.started = ""Could not start {app}""" & LF;
      File : Ada.Streams.Stream_IO.File_Type;
      Args : Messages.Arguments.Arguments;
   begin
      Ada.Streams.Stream_IO.Create (File, Ada.Streams.Stream_IO.Out_File, Path);
      String'Write (Ada.Streams.Stream_IO.Stream (File), Text);
      Ada.Streams.Stream_IO.Close (File);

      Assert (Catalog.Text ("plain") = "Plain text", "a key with no placeholder");
      Messages.Arguments.Set (Args, "app", "Firefox");
      Assert (Catalog.Text ("started", Args) = "Could not start Firefox",
              "the placeholder is filled from the arguments, got " & Catalog.Text ("started", Args));
      Assert (Catalog.Text ("missing", Args) = "missing", "an unknown key comes back unchanged");

      Ada.Directories.Delete_File (Path);
   end Test_Text;

end Messages.Runtime.Tests.Program_Catalog;
