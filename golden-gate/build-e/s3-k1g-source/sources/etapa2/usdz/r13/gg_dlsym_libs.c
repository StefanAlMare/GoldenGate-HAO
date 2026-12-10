/* GG-USDZ-R13 bibliotecile de test pentru dlsym (patch 18): libggb exportă gg_dep_fn/gg_dep_var, libgga depinde de
 * libggb (gg_a_fn), libggc depinde de libgga (gg_c_fn). Numele de instalare @loader_path/…: aceeași formă ca în cache. */
#if defined(GG_LIB_B)
int gg_dep_var = 0x77;
int gg_dep_fn(void) { return 0x4242; }
#elif defined(GG_LIB_A)
extern int gg_dep_fn(void);
int gg_a_fn(void) { return gg_dep_fn() + 1; }
#elif defined(GG_LIB_C)
extern int gg_a_fn(void);
int gg_c_fn(void) { return gg_a_fn() + 1; }
#endif
