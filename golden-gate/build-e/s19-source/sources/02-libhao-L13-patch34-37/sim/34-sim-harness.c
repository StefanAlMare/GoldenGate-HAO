#include <stdio.h>
#include <stdint.h>
#include <stdbool.h>
#include <string.h>
#include <unistd.h>
#include <assert.h>
typedef char *caddr_t_;
#define caddr_t caddr_t_
enum { WARN_BUDGET = 32 };
static int cache_full, warn_pending;
static uint8_t *cache_ptr;
static uint64_t st_budget_reads, st_budget_fp, st_budget_limit, st_budget_reserve;
static struct { unsigned aot_limit_kb; } hao_opt;
/* mock ledger */
static int m_fail_tmpl, m_fail_ent, m_ix = 37, m_nt = 120, m_ne = 120, m_calls_t, m_calls_e;
static int64_t m_bal; static uint64_t m_lim;
int ledger(int cmd, caddr_t a1, caddr_t a2, caddr_t a3) {
    (void)a3;
    if (cmd == 2) { m_calls_t++; if (m_fail_tmpl) return -1;
        struct { char name[32], group[32], units[32]; } *t = (void *)a1; int *n = (int *)a2;
        if (*n < m_nt) return -1; *n = m_nt; for (int k = 0; k < m_nt; k++) snprintf(t[k].name, 32, k == m_ix ? "phys_footprint" : "e%d", k); return 0; }
    if (cmd == 1) { m_calls_e++; if (m_fail_ent) return -1; assert((intptr_t)a1 == getpid());
        struct { int64_t balance, credit, debit; uint64_t limit, refill_period, last_refill; } *e = (void *)a2; int *n = (int *)a3;
        if (*n < m_ne) return -1; *n = m_ne; memset(e, 0, sizeof *e * m_ne); if (m_ix < m_ne) { e[m_ix].balance = m_bal; e[m_ix].limit = m_lim; } return 0; }
    return -1;
}
#include "ext-budget.c"
#define KB 1024ull
#define MB (1024ull*1024)
static uint8_t arena[64 << 20];
static void reset(void){ cache_full=0; warn_pending=0; budget_next=0; budget_fills=0; budget_off=0; budget_ix=-1; st_budget_reads=0; m_fail_tmpl=m_fail_ent=0; m_ix=37; m_nt=m_ne=120; m_calls_t=m_calls_e=0; hao_opt.aot_limit_kb=0; cache_ptr=arena; }
int main(void){
    int fails=0;
#define CHECK(c, msg) do { if (c) printf("PASS  %s\n", msg); else { printf("FAIL  %s\n", msg); fails++; } } while (0)
    reset(); m_lim = INT64_MAX; m_bal = 50*MB;
    CHECK(code_budget_ok(false) && !cache_full && !budget_off && m_calls_e==1, "fara limita: true, citit o data");
    CHECK(code_budget_ok(false) && m_calls_e==1, "fara limita: sub pas nu reciteste");
    cache_ptr += 16*KB; CHECK(code_budget_ok(false) && m_calls_e==2 && m_calls_t==1, "fara limita: reciteste dupa 16 KB, sablonul o singura data");
    reset(); m_lim = 15*MB; m_bal = 10*MB;
    CHECK(code_budget_ok(false) && !cache_full, "15 MB, amprenta 10 MB: true");
    cache_ptr += 16*KB; m_bal = 13*MB+200*KB;
    CHECK(!code_budget_ok(false) && cache_full && (warn_pending & WARN_BUDGET) && st_budget_fp==m_bal && st_budget_limit==15*MB && st_budget_reserve==15*MB/8, "15 MB, amprenta 13,2 MB (rezerva 1,875): false, cache_full, avertisment");
    CHECK(!code_budget_ok(true) && !code_budget_ok(false), "dupa oprire: mereu false");
    reset(); m_lim = 15*MB; m_bal = 13*MB;   /* 15-13 = 2 MB > 1.875 */
    CHECK(code_budget_ok(false) && !cache_full, "15 MB, amprenta 13,0 MB: inca true");
    reset(); m_lim = 8*MB; m_bal = 6*MB+600*KB;  /* rezerva minima 1,5 MB: 8-6,59=1,41 < 1,5 */
    CHECK(!code_budget_ok(false) && st_budget_reserve==1536*KB, "8 MB: rezerva minima 1,5 MB aplicata");
    reset(); m_lim = 15*MB; m_bal = 16*MB;
    CHECK(!code_budget_ok(false), "amprenta peste limita: false");
    reset(); m_fail_ent = 1; m_lim = 15*MB; m_bal = 14*MB;
    CHECK(code_budget_ok(false) && budget_off && !cache_full, "ledger refuzat: bugetul se opreste, true");
    int c = m_calls_e; cache_ptr += 1*MB; code_budget_ok(false); code_budget_ok(true);
    CHECK(m_calls_e==c, "ledger refuzat: nu mai incearca");
    reset(); m_ix = 500; m_lim = 15*MB; m_bal = 14*MB;
    CHECK(code_budget_ok(false) && budget_off, "sablon fara phys_footprint: bugetul oprit");
    reset(); m_ix = 100; m_ne = 90; m_lim = 15*MB; m_bal = 14*MB;
    CHECK(code_budget_ok(false) && budget_off, "intrari mai putine decat indexul: bugetul oprit");
    reset(); m_lim = INT64_MAX; m_bal = 14*MB; hao_opt.aot_limit_kb = 15360;
    CHECK(!code_budget_ok(false) && st_budget_limit==15*MB, "HAO_AOT_LIMIT_KB inlocuieste limita");
    reset(); m_lim = 15*MB; m_bal = 10*MB;
    int n0 = m_calls_e; for (int k=0;k<7;k++) code_budget_ok(true);
    CHECK(m_calls_e==n0, "umplerile lenese: 7 fara citire");
    code_budget_ok(true); CHECK(m_calls_e==n0+1, "a 8-a umplere citeste");
    m_bal = 14*MB; for (int k=0;k<7;k++) CHECK(code_budget_ok(true), "intre citiri: true");
    CHECK(!code_budget_ok(true) && cache_full, "la urmatoarea citire (a 8-a) se opreste");
    reset(); m_lim = 15*MB; m_bal = -5;
    CHECK(code_budget_ok(false) && budget_off, "sold negativ: bugetul oprit");
    printf("REZULTAT %s (%d esecuri)\n", fails ? "FAIL" : "PASS", fails);
    return fails != 0;
}
