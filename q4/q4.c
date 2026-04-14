#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <dlfcn.h>

typedef int(*func) (int, int); 

int main(){
    int n1; 
    int n2; 
    char op_func[6]; 
    
   
    while (scanf("%5s %d %d", op_func, &n1, &n2) == 3) {

        char lib_name[32];
        snprintf(lib_name, sizeof(lib_name), "./lib%s.so", op_func);

        void *handle = dlopen(lib_name, RTLD_LAZY); 

        if (!handle) {
            fprintf(stderr, "Error loading library %s: %s\n", lib_name, dlerror());
            continue; 
        }
        
        dlerror(); 
         
        func fnc = (func) dlsym(handle, op_func);

        char *error = dlerror();
        if (error != NULL) {
            fprintf(stderr, "Symbol error: %s\n", error);
            dlclose(handle); 
            continue;
        } 
        
        int result = fnc(n1, n2);
        printf("%d\n", result);
        
        dlclose(handle);
    }
    
    return 0;
}