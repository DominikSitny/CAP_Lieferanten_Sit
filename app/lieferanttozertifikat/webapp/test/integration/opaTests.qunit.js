sap.ui.require(
    [
        'sap/fe/test/JourneyRunner',
        'lieferanttozertifikat/test/integration/FirstJourney',
		'lieferanttozertifikat/test/integration/pages/LieferantenList',
		'lieferanttozertifikat/test/integration/pages/LieferantenObjectPage',
		'lieferanttozertifikat/test/integration/pages/ZertifikateObjectPage'
    ],
    function(JourneyRunner, opaJourney, LieferantenList, LieferantenObjectPage, ZertifikateObjectPage) {
        'use strict';
        var JourneyRunner = new JourneyRunner({
            // start index.html in web folder
            launchUrl: sap.ui.require.toUrl('lieferanttozertifikat') + '/index.html'
        });

       
        JourneyRunner.run(
            {
                pages: { 
					onTheLieferantenList: LieferantenList,
					onTheLieferantenObjectPage: LieferantenObjectPage,
					onTheZertifikateObjectPage: ZertifikateObjectPage
                }
            },
            opaJourney.run
        );
    }
);