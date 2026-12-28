#import <Foundation/Foundation.h>
#import <sys/sysctl.h>
#import <sys/utsname.h>
#include <string.h>

%hookf(int, sysctlbyname, const char *name, void *oldp, size_t *oldlenp, void *newp, size_t newlen) {
    if (name && strcmp(name, "hw.machine") == 0) {
        const char *fakeModel = "iPad13,18";
        size_t len = strlen(fakeModel) + 1;
        if (oldp && oldlenp && *oldlenp >= len) {
            memcpy(oldp, fakeModel, len);
        }
        if (oldlenp) *oldlenp = len;
        return 0;
    }
    if (name && strcmp(name, "hw.memsize") == 0) {
        uint64_t fakeMem = 4294967296ULL;
        if (oldp && oldlenp && *oldlenp >= sizeof(fakeMem)) {
            *(uint64_t *)oldp = fakeMem;
        }
        if (oldlenp) *oldlenp = sizeof(fakeMem);
        return 0;
    }
    return %orig;
}

%hookf(int, uname, struct utsname *value) {
    int ret = %orig;
    if (ret == 0 && value) {
        strcpy(value->machine, "iPad13,18");
    }
    return ret;
}

%hook NSProcessInfo
- (unsigned long long)physicalMemory {
    return 4294967296ULL;
}
%end
