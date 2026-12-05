package marketstagger;

import com.fs.starfarer.api.EveryFrameScript;
import com.fs.starfarer.api.Global;
import com.fs.starfarer.api.campaign.SectorAPI;
import com.fs.starfarer.api.campaign.econ.EconomyAPI;
import com.fs.starfarer.api.campaign.econ.MarketAPI;
import com.fs.starfarer.api.campaign.econ.MarketConditionAPI;
import java.util.ArrayList;

final class MarketStaggerScript implements EveryFrameScript {

    private final VanillaMarketAdvance vanillaMarketAdvance;
    private final StaggeredScheduler<MarketAPI> scheduler;

    MarketStaggerScript(VanillaMarketAdvance vanillaMarketAdvance, int ticksPerCycle) {
        this.vanillaMarketAdvance = vanillaMarketAdvance;
        this.scheduler = new StaggeredScheduler<>(ticksPerCycle, MarketAPI::advance);
    }

    @Override
    public boolean isDone() {
        return false;
    }

    @Override
    public boolean runWhilePaused() {
        return true;
    }

    @Override
    public void advance(float amount) {
        SectorAPI sector = Global.getSector();
        EconomyAPI economy = sector.getEconomy();
        if (!vanillaMarketAdvance.controls(economy)) {
            return;
        }
        vanillaMarketAdvance.setSkipped(economy, true);
        if (sector.isPaused()) {
            advanceConditionsThatRunWhilePaused(economy, amount);
        } else {
            scheduler.advance(economy.getMarketsCopy(), amount);
        }
    }

    private static void advanceConditionsThatRunWhilePaused(EconomyAPI economy, float amount) {
        for (MarketAPI market : economy.getMarketsCopy()) {
            for (MarketConditionAPI condition : new ArrayList<>(market.getConditions())) {
                if (condition.getPlugin().runWhilePaused()) {
                    condition.getPlugin().advance(amount);
                }
            }
        }
    }
}
