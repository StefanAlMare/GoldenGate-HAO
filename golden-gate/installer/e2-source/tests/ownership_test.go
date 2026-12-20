// Independent acceptance test for the E2 snapshot. Uses only scratch's fake runner.
package scratch

import (
	"strings"
	"testing"
)

func TestCloseRequiresLiveOwnership(t *testing.T) {
	for _, scenario := range []string{"replacement", "failed-initial-check"} {
		t.Run(scenario, func(t *testing.T) {
			f := &fake{}
			if scenario == "failed-initial-check" {
				f.image = "/fixtures/unrelated.img"
				if _, err := open(t, f, base(t)); err == nil {
					t.Fatal("unexpected acceptance")
				}
			} else {
				s, err := open(t, f, base(t))
				if err != nil {
					t.Fatal(err)
				}
				f.calls = nil
				f.fsDev = "/dev/disk99s1"
				f.image = "/fixtures/replacement.img"
				_ = s.Close(t.Context())
			}
			for _, call := range f.calls {
				if strings.HasPrefix(call, "umount ") || strings.HasPrefix(call, "hdiutil detach ") {
					t.Errorf("unsafe cleanup requested through fake runner: %s", strings.Fields(call)[0])
				}
			}
		})
	}
}
