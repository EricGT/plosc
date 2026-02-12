cmake_minimum_required(VERSION 3.10)
project(swipl-osc)

include("../cmake/PrologPackage.cmake")

find_package(liblo CONFIG)

if(liblo_FOUND)

swipl_plugin(
    osc
    MODULE osc4pl
    C_SOURCES osc4pl.c
    C_LIBS liblo::liblo
    THREADED
    PL_LIBS osc.pl)

test_libs(osc PACKAGES clib)

endif(liblo_FOUND)
