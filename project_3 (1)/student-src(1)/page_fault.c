#include "mmu.h"
#include "pagesim.h"
#include "swapops.h"
#include "stats.h"

#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wunused-parameter"

/**
 * --------------------------------- PROBLEM 6 --------------------------------------
 * Checkout PDF section 7 for this problem
 * 
 * Page fault handler.
 * 
 * When the CPU encounters an invalid address mapping in a page table, it invokes the 
 * OS via this handler. Your job is to put a mapping in place so that the translation 
 * can succeed.
 * 
 * @param addr virtual address in the page that needs to be mapped into main memory.
 * 
 * HINTS:
 *      - You will need to use the global variable current_process when
 *      altering the frame table entry.
 *      - Use swap_exists() and swap_read() to update the data in the 
 *      frame as it is mapped in.
 * ----------------------------------------------------------------------------------
 */
void page_fault(vaddr_t address) {
    // TODO: Get a new frame, then correctly update the page table and frame table

    //Get the page table entry for the faulting virtual address.
    vpn_t vpn = get_vaddr_vpn(address);
    pte_t* entryPointer = (pte_t*) (mem + PTBR * PAGE_SIZE) + vpn;

    //Using free_frame() get the PFN of a new frame.
    pfn_t freePFN = free_frame();
    (*entryPointer).pfn = freePFN;
    entryPointer->valid = 1;
    entryPointer->dirty = 0;


    //frame table entry
    fte_t* ftEntry = frame_table + freePFN;
    ftEntry->process = current_process;
    ftEntry->vpn = vpn;
    ftEntry->mapped = 1;
    ftEntry->protected = 0;
    entryPointer->referenced = 1;



    //Check to see if there is an existing swap entry for the faulting page table entry. 
    //If a swap entry exists, then use swap_read() to read in the saved frame into the new frame, otherwise
    //clear the new frame.
    //Update the mapping from VPN to the new PFN in the current process’ page table.
    //Update the flags in the corresponding frame table entry.

    if (swap_exists(NULL)) {
        //read swap
        uint8_t* temp = mem + (freePFN * PAGE_SIZE);
        swap_read(entryPointer, temp);

    } else {
        //clear
        uint8_t* temp = mem + (freePFN * PAGE_SIZE);
        memset(temp, 0, PAGE_SIZE);

    }

    //UPDATE
    stats.page_faults++;
}

#pragma GCC diagnostic pop
