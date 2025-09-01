#!/usr/bin/env nextflow

nextflow.enable.dsl = 2

/**
===============================
Illumina Demux Pipeline
===============================

This Pipeline performs demultiplexing of Illumina runs

### Homepage / git
git@github.com:marchoeppner/illumina_demux.git

**/

// Pipeline version
params.version = workflow.manifest.version

include { ILLUMINA_DEMUX }      from './workflows/illumina_demux'
include { PIPELINE_COMPLETION } from './subworkflows/pipeline_completion'
include { paramsSummaryLog }    from 'plugin/nf-schema'

workflow {

    multiqc_report = Channel.from([])
    if (!workflow.containerEngine) {
        log.info "\033[1;31mRunning with Conda is currently not supported!\033[0m\n"
    }

    WorkflowMain.initialise(workflow, params, log)
    WorkflowPipeline.initialise(params, log)

    // Print summary of supplied parameters
    log.info paramsSummaryLog(workflow)

    ILLUMINA_DEMUX()

    multiqc_report = multiqc_report.mix(ILLUMINA_DEMUX.out.qc).toList()
    
    // Reporting worfklow
    PIPELINE_COMPLETION()

}
