SECTIONS
{
    . = 0x40;
    .vectortable : {project_source/boot/prj_vectortable.o(.text)}
    . = 0x80;
    .boot : {project_source/boot/prj_boot.o(.text)}
    .text : {./project_source/*(.text)}
}