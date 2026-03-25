#include "difusion_lib.h"
#include <stdio.h>
#include <stdlib.h>

int main(void) {
    printf("--- 2D Diffusion Simulation (Sequential) ---\n");

    double w;
    double h;
    double dx;
    double dy;

    printf("Enter plate width (w): ");
    if (scanf("%lf", &w) != 1) {
        fprintf(stderr, "Error: invalid input for w\n");
        return EXIT_FAILURE;
    }

    printf("Enter plate height (h): ");
    if (scanf("%lf", &h) != 1) {
        fprintf(stderr, "Error: invalid input for h\n");
        return EXIT_FAILURE;
    }

    printf("Enter x step (dx): ");
    if (scanf("%lf", &dx) != 1) {
        fprintf(stderr, "Error: invalid input for dx\n");
        return EXIT_FAILURE;
    }

    printf("Enter y step (dy): ");
    if (scanf("%lf", &dy) != 1) {
        fprintf(stderr, "Error: invalid input for dy\n");
        return EXIT_FAILURE;
    }

    SimParams *params = create_sim_params(w, h, dx, dy);

    printf("\nComputed parameters:\n");
    printf("Grid points in x (nx): %d\n", params->nx);
    printf("Grid points in y (ny): %d\n", params->ny);
    printf("Time step (dt): %.6f\n", params->dt);

    if (params->nx > 1000 || params->ny > 1000) {
        printf("\nWarning: very large grid (%d x %d).\n", params->nx, params->ny);
        printf("This may consume significant memory. Continue? (y/n): ");

        char answer;
        if (scanf(" %c", &answer) != 1) {
            fprintf(stderr, "Error reading response\n");
            free_sim_params(params);
            return EXIT_FAILURE;
        }

        if (answer != 'y' && answer != 'Y') {
            printf("Simulation canceled.\n");
            free_sim_params(params);
            return EXIT_SUCCESS;
        }
    }

    Matrix *u0 = create_matrix(params->nx, params->ny);
    Matrix *u = create_matrix(params->nx, params->ny);

    clock_t start = clock();

    initialize_conditions(u0, params);
    copy_matrix(u0, u);

    int steps_to_save[] = {0, 10, 50, 100};
    int total_steps = 101;
    const char *output_prefix = "diffusion";

    for (int step = 0; step < total_steps; ++step) {
        time_step(u0, u, params);
        copy_matrix(u, u0);

        if (is_in_list(steps_to_save, 4, step)) {
            printf("Saving step %d\n", step);
            save_csv(u, step, output_prefix);
        }
    }

    clock_t end = clock();
    double elapsed_time = (double)(end - start) / CLOCKS_PER_SEC;

    free_matrix(u0);
    free_matrix(u);
    free_sim_params(params);

    printf("\nSimulation completed.\n");
    printf("Data saved with prefix: %s\n", output_prefix);
    printf("Execution time: %.4f seconds\n", elapsed_time);

    return EXIT_SUCCESS;
}