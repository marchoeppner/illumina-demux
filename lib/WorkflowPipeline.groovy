//
// This file holds functions to validate user-supplied arguments
//

class WorkflowPipeline {

    //
    // Check and validate parameters
    //
    public static void initialise( params, log) {
        if (!params.run_name) {
            log.info 'Must provide a run_name (--run_name)'
            System.exit(1)
        }
        if (!params.input) {
            log.info "Pipeline requires a run directory as input (--input)"
            System.exit(1)
        }
        if (!params.samplesheet) {
            log.info "No sample sheet specified (--samplesheet) - will look for it in the run directory..."
        }
    }

}
